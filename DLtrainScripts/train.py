"""
Main train + validation script

Author : Fabian Yii
Email  : fabian.yii@cityu-dg@edu.cn or fslyii@hotmail.com

2026 
"""

import os
import torch
import argparse
import config
import pandas as pd
from model import ASnet
from dataset import DatasetGenerator
from utils import corneaIrisSegLossFn, SSlossFn, computeMeanStd, trainStep
from torch.utils.data import DataLoader, ConcatDataset, WeightedRandomSampler
join = os.path.join



## Get command line arguments
def getArgs():
    parser = argparse.ArgumentParser(description = 'ASnet training script')
    parser.add_argument('--mode', type = str)
    parser.add_argument('--batchSize', type = int, default = 16)
    parser.add_argument('--nEpochs', type = int, default = 50)
    parser.add_argument('--nWorkers', type = int, default = 0)
    parser.add_argument('--lr', type = float, default = 1e-3)
    parser.add_argument('--computeDatasetMeanStd', action = 'store_true')
    return parser.parse_args()



## Main train + validation script
def main():

    # Get arguments
    args = getArgs()
    device = config.DEVICE
    SAVE_DIR = config.SAVE_DIR
    os.makedirs(SAVE_DIR, exist_ok = True)
    mode = args.mode
    
    if mode == 'corneaIrisSegmentation':
        dfPath = config.CORNEA_IRIS_DF_PATH 
        datasetMean = config.CORNEA_IRIS_MEAN
        datasetStd = config.CORNEA_IRIS_STD
    
    elif mode == 'SSlocalisation':
        dfPath = config.SS_DF_PATH
        datasetMean = config.SS_MEAN
        datasetStd = config.SS_STD
    
    # Read master dataframe with image & mask paths
    df = pd.read_excel(dfPath)
        
    # Get mean and std of the dataset for normalisation
    if args.computeDatasetMeanStd:
        datasetMean, datasetStd = computeMeanStd(df[df.set == 'train'].imagePath.tolist())
    
    # Initialise train dataset and loader
    if mode == 'SSlocalisation':
        finalTrainDataset = DatasetGenerator(df, 'train', mode, datasetMean, datasetStd)
        trainSampler = None

    else:
        trainDatasets = []
        for datasetName in ['AIDK', 'MCOA', 'META']:
            dataset = DatasetGenerator(df[df.dataset == datasetName], 'train', mode, datasetMean, datasetStd)
            trainDatasets.append(dataset) 
        finalTrainDataset = ConcatDataset(trainDatasets) # concatenate train datasets
        
        # Initialise training data sampler (each unique ID has the same probability of being sampled, regardless of the number of images per ID)
        IDcounts = df[df.set == 'train'].id.value_counts()
        sliceW = 1.0 / df[df.set == 'train'].id.map(IDcounts)
        trainSampler = WeightedRandomSampler(torch.DoubleTensor(sliceW.to_list()), num_samples = len(sliceW), replacement = True)
    
    trainLoader = DataLoader(finalTrainDataset, batch_size = args.batchSize, sampler = trainSampler, num_workers = args.nWorkers)
    
    # Initialise validation dataset and loader
    valDataset = DatasetGenerator(df, 'val', mode, datasetMean, datasetStd)
    valLoader = DataLoader(valDataset, batch_size = 1, shuffle = False, num_workers = args.nWorkers)
    
    # Initialise model and optimiser (ADAM)
    model = ASnet(mode)
    optimiser = torch.optim.Adam(filter(lambda p: p.requires_grad, model.parameters()), lr = args.lr)

    # Initialise loss function and empty arrays for storing training + validation results
    if mode == 'corneaIrisSegmentation':
        lossFn = corneaIrisSegLossFn().to(device)
        results = pd.DataFrame(columns = ['epoch', 'trainLoss', 'valLoss', 'valLossAIDK', 'valLossMCOA', 'valLossMETA'])
    
    elif mode == 'SSlocalisation':
        lossFn = SSlossFn().to(device)
        results = pd.DataFrame(columns = ['epoch', 'trainLoss', 'valLoss', 'valLossAGE'])
    
    # Initialise learning rate scheduler (cosine annealing)
    LRscheduler = torch.optim.lr_scheduler.CosineAnnealingLR(optimiser, T_max = args.nEpochs)
        
    # Start training + validation loop
    bestValLoss = float('inf') 
    for epoch in range(args.nEpochs):   
        
        print(f'Epoch {epoch+1}/{args.nEpochs}')
        trainEpochLoss, valEpochLoss, valLosses = trainStep(mode, trainLoader, valLoader, model, optimiser, lossFn, LRscheduler)
        
        if mode == 'corneaIrisSegmentation':
            results.loc[epoch] = [epoch+1, trainEpochLoss, valEpochLoss, valLosses['AIDK']['total'], valLosses['MCOA']['total'], valLosses['META']['total']]
            
        elif mode == 'SSlocalisation':
            results.loc[epoch] = [epoch+1, trainEpochLoss, valEpochLoss, valLosses['AGE']['total']]

        # Save training + validation results to an Excel file
        results.to_excel(join(SAVE_DIR, f'{mode}.xlsx'), index = False)
        
        # Save model weights if weighted validation loss improves
        if valEpochLoss < bestValLoss:
            savePath = join(SAVE_DIR, f'{mode}.pth') 
            torch.save(model.model.state_dict(), savePath)
            
            # Update best validation loss
            bestValLoss = valEpochLoss        


if __name__ == '__main__':
    main()