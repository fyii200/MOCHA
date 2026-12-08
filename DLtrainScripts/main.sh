#!/bin/bash
set -e

echo 'Training corneoscleral + iris segmentation model...'
python train.py --nEpochs 50 --lr 1e-3 --batchSize 16 --computeDatasetMeanStd --mode corneaIrisSegmentation

echo 'Training scleral spur localisation model...'
python train.py --nEpochs 50 --lr 1e-3 --batchSize 16 --computeDatasetMeanStd --mode SSlocalisation

echo 'Training corneoscleral + iris segmentation model...'
python train.py --nEpochs 2 --lr 1e-3 --batchSize 16 --computeDatasetMeanStd --mode corneaIrisSegmentation

echo 'Training completed'