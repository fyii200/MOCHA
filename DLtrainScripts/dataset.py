"""
Custom dataset class for loading and preprocessing datasets

Author : Fabian Yii
Email  : fabian.yii@cityu-dg@edu.cn or fslyii@hotmail.com

2026 
"""

import os
import torch
import numpy as np
import cv2 as cv
import config
from utils import augment, cropWithPadding
from torch.utils.data import Dataset
from torchvision import transforms



class DatasetGenerator(Dataset):
    def __init__(self, dataFrame, set, mode, datasetMean, datasetStd):
        """
        Args:
              dataFrame (pd.DataFrame)         : Dataframe containing names of input images (column must be called 'name')
              set (str)                        : Train, val or test (if train, data augmentation will be applied)
              mode (str)                       : 'corneaIrisSegmentation' or 'SSlocalisation'
              datasetMean (float)              : Mean of the train set for normalisation
              datasetStd (float)               : Standard deviation of the train set for normalisation
        """

        self.dataFrame = dataFrame
        self.set = set
        self.mode = mode
        self.normalise = transforms.Normalize(mean=[datasetMean], std=[datasetStd])

        if self.set == 'train':
            self.dataFrame = self.dataFrame[self.dataFrame.set == 'train']

        elif self.set == 'val':
            self.dataFrame = self.dataFrame[self.dataFrame.set == 'val']

        elif self.set == 'test':
            self.dataFrame = self.dataFrame[self.dataFrame.set == 'test']
        
    def __getitem__(self, index):
        """
        Out:
              imageName (str)        : Image names; one name per image with length [B]
              dataset (str)          : Dataset name (only returned if set = 'val' or 'test')
              image (3D tensor)      : Batch of B-scans [B,H,W]
              GT (3D tensor)         : Ground truth segmentation masks [B,H,W]
              imageLeft (3D tensor)  : Batch of left-side B-scans [B,H,W]
              imageRight (3D tensor) : Batch of right-side B-scans [B,H,W]
              GTleft (2D tensor)     : Ground truth left scleral spur relative position (0-1) mapped to image size [256, 256] alongside presence flags [B, 3 -> (x,y,present?)]
              GTright (2D tensor)    : Ground truth right scleral spur relative position (0-1) mapped to image size [256, 256] alongside presence flags [B, 3 -> (x,y,present?)]
        """
        
        # Load image
        resizeDim  = (256, 256)
        imageName = self.dataFrame.name.iloc[index]
        imagePath = self.dataFrame.imagePath.iloc[index]
        image = cv.imread(imagePath, cv.IMREAD_GRAYSCALE)
        dataset = self.dataFrame.dataset.iloc[index]

        if self.mode == 'corneaIrisSegmentation':
            
            # Read ground truth cornea + iris mask
            maskPath  = self.dataFrame.maskPath.iloc[index] 
            mask = cv.imread(maskPath, cv.IMREAD_GRAYSCALE)    
            
            # Resize image and mask
            image = cv.resize(image, resizeDim, interpolation = cv.INTER_LINEAR)
            mask  = cv.resize(mask, resizeDim, interpolation = cv.INTER_NEAREST)
            
            # Convert mask to 3D array with shape [B,H,W]
            mask = torch.from_numpy(mask).unsqueeze(0)
            
            # Scale to [0,1] range and convert to tensor
            image = torch.from_numpy(image / np.max(image)).unsqueeze(0).float()
            
            # Apply data augmentation if in training mode
            if self.set == 'train':
                image, mask, _ = augment(image, mask, None)
            
            # Normalise image
            image = self.normalise(image)
            
            # Return
            GT = mask.to(config.DEVICE, torch.long).squeeze(0) # Convert to long tensor [H, W] for cross-entropy loss
            return imageName, dataset, image, GT

        elif self.mode == 'SSlocalisation': 
            cropSize = 400
            maxNoise = 50
            
            # Scale images to [0,1] range and conver
            image = image / np.max(image)
            
            # Left scleral spur
            x1 = float(self.dataFrame.x1.iloc[index]) # ground truth scleral spur coordinates
            y1 = float(self.dataFrame.y1.iloc[index])
            if self.set == 'train':
                imageLeft, _, _, GTxCropped, GTyCropped = cropWithPadding(image, x1, y1, x1, y1, maxNoise = maxNoise, cropSize = cropSize)
            else:
                stageOneX1 = float(self.dataFrame.stageOneSSleftX.iloc[index])
                stageOneY1 = float(self.dataFrame.stageOneSSleftY.iloc[index])
                imageLeft, _, _, GTxCropped, GTyCropped = cropWithPadding(image, stageOneX1, stageOneY1, x1, y1, maxNoise = 0, cropSize = cropSize)
            ptsLeft = torch.tensor([GTxCropped, GTyCropped]) # GT in zoomed image
            
            # Right scleral spur
            x2 = float(self.dataFrame.x2.iloc[index])
            y2 = float(self.dataFrame.y2.iloc[index])
            if self.set == 'train':
                imageRight, _, _, GTxCropped, GTyCropped = cropWithPadding(image, x2, y2, x2, y2, maxNoise = maxNoise, cropSize = cropSize)
            else:
                stageOneX2 = float(self.dataFrame.stageOneSSrightX.iloc[index])
                stageOneY2 = float(self.dataFrame.stageOneSSrightY.iloc[index])
                imageRight, _, _, GTxCropped, GTyCropped = cropWithPadding(image, stageOneX2, stageOneY2, x2, y2, maxNoise = 0, cropSize = cropSize)
            ptsRight = torch.tensor([GTxCropped, GTyCropped]) # GT in zoomed image
            imageLeft = torch.from_numpy(imageLeft).unsqueeze(0).float()
            imageRight = torch.from_numpy(imageRight).unsqueeze(0).float()
            
            # Apply data augmentation if in training mode
            if self.set == 'train':
                imageLeft, mask, ptsLeft = augment(imageLeft, None, ptsLeft)
                imageRight, mask, ptsRight = augment(imageRight, None, ptsRight)
            
            # Convert scleral spur coordinates to relative position (ranging from 0 to 1)
            x1 = ptsLeft[0].item() / cropSize
            y1 = ptsLeft[1].item() / cropSize
            x2 = ptsRight[0].item() / cropSize
            y2 = ptsRight[1].item() / cropSize
            
            # Point presence flags (1 if present, 0 if absent)
            p1 = 1 if x1 > 0 and y1 > 0 else 0
            p2 = 1 if x2 > 0 and y2 > 0 else 0
            GTleft = torch.tensor([x1, y1, p1], dtype = torch.float32, device = config.DEVICE)
            GTright = torch.tensor([x2, y2, p2], dtype = torch.float32, device = config.DEVICE)
            
            # Normalise image
            imageLeft = self.normalise(imageLeft)
            imageRight = self.normalise(imageRight)
            
            # Return
            return imageName, dataset, imageLeft, GTleft, imageRight, GTright


    def __len__(self):
        return len(self.dataFrame.name)
    