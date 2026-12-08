# config file
import os
import torch
join = os.path.join

### Replace '...' ###

# Project directory (MOCHA home directory)
HOME_DIR = join('...', 'MOCHA')

# Dataset paths
CORNEA_IRIS_DF_PATH = join(HOME_DIR, '...')
SS_DF_PATH = join(HOME_DIR, '...')

# Weights directory
SAVE_DIR = join(HOME_DIR, '...')

# Dataset normalisation values
CORNEA_IRIS_MEAN = 0.1412
CORNEA_IRIS_STD = 0.1482
SS_MEAN = 0.0763
SS_STD = 0.1286

# Device
if torch.cuda.is_available():
    DEVICE = 'cuda'
elif torch.backends.mps.is_available():
    DEVICE = 'mps'
else:
    DEVICE = 'cpu'