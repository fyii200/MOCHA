"""
Helper functions

Author : Fabian Yii
Email  : fabian.yii@cityu-dg.edu.cn or fslyii@hotmail.com

2026 
"""

import config
import pandas as pd
import numpy as np
import torch
import cv2 as cv
import torch.nn as nn
import torchvision.transforms as T
import torchvision.transforms.functional as TF
from tqdm import tqdm



# Normalise input image
def preprocess(img, datasetMean, datasetStd):
    """
    Args:
          img (2D array)      : Input image [H, W]
          datasetMean (float) : Mean pixel value of the training set
          datasetStd (float)  : Standard deviation of pixel values of the training set
    Out:
          img (3D tensor)     : Transformed image [1, H, W] (normalised using dataset mean and std)
    """
    img = cv.resize(img, (256,256), interpolation = cv.INTER_LINEAR)
    img = torch.from_numpy(img / np.max(img)).unsqueeze(0).float()
    img = TF.normalize(img, mean = [datasetMean], std = [datasetStd])

    return img



# Data augmentations.
def augment(img, mask, pts = None):
    """
    Args:
          img (3D tensor)   : Input image [B,H,W]
          mask (3D tensor)  : Ground truth mask [B,H,W]
          pts (2D tensor)   : Ground truth scleral spur coordinates [B,3] (optional: set to None for segmentation)
        
    Out: 
          img (3D tensor)   : Augmented images [B,H,W]
          mask (3D tensor)  : Augmented masks [B,H,W]
          pts (2D tensor)   : Scleral spur coordinates following augmentation [B,3]; returned if pts are provided
    """    
    
    # Initialise random affine transformation
    if pts is None:
        # Random affine transformation with scaling and shearing (for segmentation task)
        imgAffine = T.RandomAffine(degrees = (-45,45), translate = (0,0.2), scale = (0.5,1.5), shear = (-30,30))
    else:
        # Random affine transformation without scaling and shearing (for scleral spur localisation)
        imgAffine = T.RandomAffine(degrees = (-45,45), translate = (0.2,0.2), scale = None, shear = None)
    
    # Random affine transformation
    oriH, oriW = img.shape[-2:]
    if torch.rand(1).item() < 0.5:
        params = imgAffine.get_params(imgAffine.degrees, imgAffine.translate, imgAffine.scale, imgAffine.shear, [oriH, oriW]) 
        img   = TF.affine(img, *params, interpolation = TF.InterpolationMode.BILINEAR, fill = imgAffine.fill)
        if mask is not None:
            mask  = TF.affine(mask, *params, interpolation = TF.InterpolationMode.NEAREST, fill = imgAffine.fill)
        if pts is not None:
            angle, translations, _, _ = params
            rad = torch.deg2rad(torch.tensor(angle))
            R = torch.tensor([[torch.cos(rad), -torch.sin(rad)], [torch.sin(rad),  torch.cos(rad)]])
            pts = pts - torch.tensor([oriW/2, oriH/2])
            pts = (pts @ R.T) 
            pts += torch.tensor([oriW/2 + translations[0], oriH/2 + translations[1]])

    # Cut (for segmentation task)
    if pts is None:
        thres = 0.5 if pts is None else 0.2
        if torch.rand(1).item() < thres:
            noiseFactor = 6
            noise = torch.randint(-oriW//noiseFactor, oriW//noiseFactor, (1,)).item()
            cropW = round(oriW/2) + noise
            img = img[:, :, :cropW]
            img = nn.functional.interpolate(img.unsqueeze(0), size = [oriH, oriW], mode = 'bilinear').squeeze(0)
            mask = mask[:, :, :cropW]
            mask = nn.functional.interpolate(mask.unsqueeze(0), size = [oriH, oriW], mode = 'nearest').squeeze(0)
        
    # Random gamma noise
    if torch.rand(1).item() < 0.5:
        gamma = torch.empty(1).uniform_(0.5, 1.5).item()
        img   = img.pow(gamma)
    
    # Random horizontal flip (for segmentation task)
    if pts is None:
        if torch.rand(1).item() < 0.5:      
            img  = torch.flip(img, dims = [2])
            mask = torch.flip(mask, dims = [2])

    # Scleral spur localisation: set all points outside the image borders to [-1, -1] to indicate that they are invisible (absent)
    if pts is not None:
        if pts[0] < 0 or pts[0] > oriW or pts[1] < 0 or pts[1] > oriH:
            pts = torch.tensor([-1, -1], dtype = torch.float32)
        
    return img, mask, pts



# Mean and std of the train dataset for normalisation
def computeMeanStd(imgPaths):
    """
    Args:
          imgPaths (list)       : List of paths to images in the training set

    Out:
          datasetMean (float)   : Mean pixel intensity in the training set
          datasetStd (float)    : Standard deviation of pixel intensities in the training set
    """
    
    # Initialise variables to compute mean and std
    sumPx = 0
    sumPx2 = 0
    numPx = 0

    for p in tqdm(imgPaths):
        img = cv.imread(p, cv.IMREAD_GRAYSCALE)
        img = img / 255.0
        sumPx += img.sum()
        sumPx2 += (img ** 2).sum()
        numPx += img.shape[0] * img.shape[1]

    datasetMean = sumPx / numPx
    datasetStd = np.sqrt((sumPx2 / numPx) - (datasetMean ** 2))

    print('Train dataset mean:', datasetMean)
    print('Train dataset std:', datasetStd)

    return datasetMean, datasetStd



# Compute mean ratio of foreground to background pixels
def computeBgToFgRatios(n = 1000):
    """
    Args:
          n (int)               : Number of images to randomly sample from the train set
    Out:
          corneaBgRatio (float) : Mean ratio of background to corneoscleral pixels
          irisBgRatio (float)   : Mean ratio of background to iris pixels
    """
    
    df = pd.read_excel(config.CORNEA_IRIS_DF_PATH)

    sumCornea = []
    sumIris = []
    sumBg = []

    for p in df.maskPath.sample(n, random_state = 10):
        i = cv.imread(p, cv.IMREAD_GRAYSCALE)
        i = cv.resize(i, (256, 256))
        sumCornea.append((i==1).sum())
        sumIris.append((i==2).sum())
        sumBg.append((i==0).sum())

    corneaBgRatio = np.round(np.mean(sumBg) / np.mean(sumCornea))
    irisBgRatio = np.round(np.mean(sumBg) / np.mean(sumIris))

    print(f'Cornea to Background Ratio: {corneaBgRatio}')
    print(f'Iris to Background Ratio: {irisBgRatio}')
        
    return corneaBgRatio, irisBgRatio



# Loss function for corneoscleral + iris segmentation
class corneaIrisSegLossFn(torch.nn.Module):
    def __init__(self):
        super(corneaIrisSegLossFn, self).__init__()
        
        # Weights for the cross entropy loss function
        corneaBgRatio, irisBgRatio = computeBgToFgRatios(n = 1000)
        irisWeight = irisBgRatio**0.5
        corneaWeight = corneaBgRatio**0.5
        print(f'Cornea CE loss weight: {corneaWeight}')
        print(f'Iris CE loss weight: {irisWeight}')
        CElossWeights = torch.tensor([1.0, corneaWeight, irisWeight], dtype = torch.float32, device = config.DEVICE)
        self.CEloss = torch.nn.CrossEntropyLoss(weight = CElossWeights).to(config.DEVICE)

    def forward(self, pred, GT):
        """
        Args:
              pred (tensor float) : Predicted mask [B, 3, H, W]
              GT (tensor float)   : Ground truth mask [B, H, W]
        Out:
              loss (tensor float) : Sum of Dice and binary cross entropy losses
        """
        
        # Dice loss
        probs = torch.softmax(pred, dim = 1)
        diceLosses = []
        
        for col in [1, 2]:   # loop through cornea and iris
            p = probs[:, col]
            g = (GT == col).float()
            inter = (p * g).sum((1,2))
            union = p.sum((1,2)) + g.sum((1,2))
            dice = (2 * inter + 1e-5) / (union + 1e-5)
            diceLosses.append(1 - dice.mean())
        diceLoss = sum(diceLosses) / len(diceLosses)
        
        # Final loss = Dice + cross entropy
        loss = self.CEloss(pred, GT.long()) + diceLoss
        
        return loss
    


# Loss function for scleral spur localisation
class SSlossFn(torch.nn.Module):
    def __init__(self):
        super(SSlossFn, self).__init__()

    def forward(self, pred, GT):
        """
        Args:
              pred (tensor float)  : Predicted scleral spur relative position [B, 2] (x, y)
              GT (tensor float)    : Ground truth scleral sour relative position [B, 3] (x, y, p), where p is the presence flag (1 if present, 0 if absent)
        Out:
              MSE (tensor float)   : Mean squared error [B]
        """
            
        presenceFlag = GT[:, 2]
        MSE = ((pred[:, 0:2] - GT[:, 0:2]) ** 2).mean(dim=1)
        MSE = MSE * presenceFlag
        MSE = MSE.sum() / presenceFlag.sum().clamp(min=1.0)

        return MSE



def cropWithPadding(image, x, y, GTx, GTy, maxNoise = 50, cropSize = 400):
    """
    Crop a square region from the input image centred at (x, y) with added random noise (pad with zeros if crop exceeds image borders)
    
    Args:
          image (numpy.ndarray)                      : Input image [H,W]
          x (int)                                    : Initial estimate of scleral spur x-coordinate
          y (int)                                    : Initial estimate of scleral spur y-coordinate
          GTx (int)                                  : Ground truth x-coordinate of scleral spur
          GTy (int)                                  : Ground truth y-coordinate of scleral spur
          maxNoise (int)                             : Maximum noise randomly added to (x,y)
          cropSize (int)                             : Size of the square crop
          
    Out:
          crop (numpy.ndarray)                       : Cropped image [cropSize,cropSize]
          x (int)                                    : Initial estimate of scleral spur x-coordinate in the cropped image
          y (int)                                    : Initial estimate of scleral spur y-coordinate in the cropped image
          GTx (int)                                  : Ground truth scleral spur x-coordinate in the cropped image
          GTy (int)                                  : Ground truth scleral spur y-coordinate in the cropped image
    """

    h, w = image.shape[:2]

    if maxNoise > 0:
        horNoise = np.random.randint(-maxNoise, maxNoise)
        verNoise = np.random.randint(-maxNoise, maxNoise)
    else:
        horNoise = 0
        verNoise = 0
    crop = np.zeros((cropSize, cropSize), dtype = image.dtype)

    horLimLeft = round(x - cropSize/2 + horNoise) # left limit of crop
    x1 = max(horLimLeft, 0) 
    verLimTop = round(y - cropSize/2 + verNoise) # top limit of crop
    y1 = max(verLimTop, 0)
    horLimRight = horLimLeft + cropSize # right limit of crop
    x2 = min(w, horLimRight) 
    verLimBottom = verLimTop + cropSize # bottom limit of crop
    y2 = min(h, verLimBottom)

    # Corresponding coordinates in cropped image
    dx1 = x1 - horLimLeft
    dy1 = y1 - verLimTop
    dx2 = dx1 + (x2 - x1)
    dy2 = dy1 + (y2 - y1)

    # Copy available image region
    if x2 > x1 and y2 > y1:
        crop[dy1:dy2, dx1:dx2] = image[y1:y2, x1:x2]

    # Initial point coordinates in cropped image
    x = x - horLimLeft
    y = y - verLimTop
    if x < 0 or x >= cropSize or y < 0 or y >= cropSize:
        x, y = -1, -1
    
    # Ground truth point coordinates in cropped image
    GTx = GTx - horLimLeft
    GTy = GTy - verLimTop
    if GTx < 0 or GTx >= cropSize or GTy < 0 or GTy >= cropSize:
        GTx, GTy = -1, -1

    return crop, x, y, GTx, GTy



# Train step (performs one train and validation epoch)
def trainStep(mode, trainLoader, valLoader, model, optimiser, lossFn, LRscheduler):
    """
    Run one training step (i.e. one epoch)
    
    Args:
          mode                            : 'corneaIrisSegmentation' or 'SSlocalisation'
          trainLoader                     : Initialised dataloader for the training set
          valLoader                       : Initialised dataloader for the validation set
          model                           : Initialised DL model
          optimiser                       : Initialised optimising algorithm
          lossFn                          : Initialised loss function
          LRscheduler                     : Initialised learning rate scheduler
          
    Out:
          trainEpochLoss (tensor float)   : Training loss (current training epoch)
          valEpochLoss (tensor float)     : Validation loss (current training epoch)
    """
    
    device = config.DEVICE
    
    ## Train epoch ##
    model.train()
    totalBatchTrainLoss = 0.
    trainBatchIter = tqdm(iter(trainLoader), desc = 'Training batch') 
    if mode == 'corneaIrisSegmentation':
        for j, (_, _, img, GT) in enumerate(trainBatchIter):
            img  = img.to(device, torch.float)
            optimiser.zero_grad(set_to_none = True)
            out  = model(img)
            loss = lossFn(out, GT)
            loss.backward()
            optimiser.step()
            totalBatchTrainLoss += loss.item()
    
    elif mode == 'SSlocalisation':
        for j, (_, _, imgLeft, GTleft, imgRight, GTright) in enumerate(trainBatchIter):
            imgLeft = imgLeft.to(device, torch.float)
            imgRight = imgRight.to(device, torch.float)
            optimiser.zero_grad(set_to_none = True)
            outLeft  = model(imgLeft)
            outRight = model(imgRight)
            lossLeft = lossFn(outLeft, GTleft)
            lossRight = lossFn(outRight, GTright)
            loss = (lossLeft + lossRight) / 2
            loss.backward()
            optimiser.step()
            totalBatchTrainLoss += loss.item()
    LRscheduler.step()
    trainEpochLoss = totalBatchTrainLoss / (j+1) 

    ## Validation epoch ##
    model.eval()
    valLosses = {'AIDK': {'total': 0., 'count': 0}, 'MCOA': {'total': 0., 'count': 0}, 'META': {'total': 0., 'count': 0}, 'AGE':  {'total': 0., 'count': 0}}
    valBatchIter = tqdm(iter(valLoader), desc = 'Validation batch')
    if mode == 'corneaIrisSegmentation':
        for _, dataset, img, GT in valBatchIter:
            img = img.to(device, torch.float)
            with torch.no_grad():
                out = model(img)
                loss = lossFn(out, GT)
            datasetName = dataset[0]
            valLosses[datasetName]['total'] += loss.item()
            valLosses[datasetName]['count'] += 1
        for datasetName in valLosses:
            count = valLosses[datasetName]['count']
            if count > 0:
                for lossName in valLosses[datasetName]:
                    if lossName != 'count':
                        valLosses[datasetName][lossName] /= count
        valEpochLossAIDK = valLosses['AIDK']['total']
        valEpochLossMCOA = valLosses['MCOA']['total']
        valEpochLossMETA = valLosses['META']['total']
        valEpochLoss = (valEpochLossAIDK + valEpochLossMCOA + valEpochLossMETA) / 3
        print(f'Train loss: {trainEpochLoss:.4f}, ' 
              f'Val loss: {valEpochLoss:.4f}, ' 
              f'AIDK: {valEpochLossAIDK:.4f}, ' 
              f'MCOA: {valEpochLossMCOA:.4f}, ' 
              f'META: {valEpochLossMETA:.4f}')

    elif mode == 'SSlocalisation':
        for _, dataset, imgLeft, GTleft, imgRight, GTright in valBatchIter:
            imgLeft = imgLeft.to(device, torch.float)
            imgRight = imgRight.to(device, torch.float)
            with torch.no_grad():
                outLeft = model(imgLeft)
                lossLeft = lossFn(outLeft, GTleft)
                outRight = model(imgRight)
                lossRight = lossFn(outRight, GTright)
                loss = (lossLeft + lossRight) / 2
            datasetName = dataset[0]
            valLosses[datasetName]['total'] += loss.item()
            valLosses[datasetName]['count'] += 1
        for datasetName in valLosses:
            count = valLosses[datasetName]['count']
            if count > 0:
                for lossName in valLosses[datasetName]:
                    if lossName != 'count':
                        valLosses[datasetName][lossName] /= count
        valEpochLoss = valLosses['AGE']['total']
        print(f'Train loss: {trainEpochLoss:.4f}, ' f'Val loss: {valEpochLoss:.4f}')

    return trainEpochLoss, valEpochLoss, valLosses



# Dice score between a predicted mask and a ground truth mask
def computeDiceScore(mask, GTmask):
    """
    Args:
             mask (numpy.ndarray)   : Predicted mask
             GTmask (numpy.ndarray) : Ground truth mask

    Returns:
             dice (float)           : Dice score
    """
    
    # Resize to 256 x 256
    GTmask = cv.resize(GTmask, (256, 256), interpolation = cv.INTER_NEAREST)
    assert mask.shape == GTmask.shape, 'Predicted mask must have shape 256 x 256.'
                    
    # Compute dice score
    intersection = np.sum((mask == 1) & (GTmask == 1))
    union = np.sum(mask == 1) + np.sum(GTmask == 1)
    dice = np.round((2.0 * intersection) / union, 4) if union > 0 else 1.0
    
    return dice