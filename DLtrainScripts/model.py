"""
Corneoscleral + iris segmentation model and scleral spur localisation model

Author : Fabian Yii
Email  : fabian.yii@cityu-dg@edu.cn or fslyii@hotmail.com

2026 
"""

import config
import torch
import torch.nn as nn
import segmentation_models_pytorch as smp
from torchvision.models import mobilenet_v3_large, MobileNet_V3_Large_Weights



class ASnet(torch.nn.Module):
    def __init__(self, mode):
        '''
        Args:
              mode (str) : 'corneaIrisSegmentation' or 'SSlocalisation'
        '''
        
        super(ASnet, self).__init__()

        self.mode = mode
        self.device = config.DEVICE
        
        # Corneoscleral + iris segmentation: initialise Unet with EfficientNet-b3 backbone
        if mode == 'corneaIrisSegmentation':
            self.model = smp.Unet(encoder_name = 'efficientnet-b3', 
                                  encoder_weights = 'imagenet', 
                                  in_channels = 1, 
                                  classes = 3)

        # Scleral spur localisation: initialise MobileNetV3 Large
        elif mode == 'SSlocalisation':
            self.model = mobilenet_v3_large(weights = MobileNet_V3_Large_Weights.DEFAULT)
            oldConv = self.model.features[0][0]
            newConv = torch.nn.Conv2d(in_channels  = 1,
                                      out_channels = oldConv.out_channels,
                                      kernel_size  = oldConv.kernel_size,
                                      stride       = oldConv.stride,
                                      padding      = oldConv.padding,
                                      bias         = False)
            with torch.no_grad(): newConv.weight[:] = oldConv.weight.mean(dim = 1, keepdim = True)
            self.model.features[0][0] = newConv  
            in_features = self.model.classifier[-1].in_features
            self.model.classifier[-1] = nn.Sequential(nn.Linear(in_features, 512),
                                                      nn.Hardswish(inplace = True),
                                                      nn.Linear(512, 2),
                                                      nn.Sigmoid()) # Sigmoid to constrain output to 0-1 range
        self.to(self.device)

    def forward(self, x):
        return self.model(x)
            
    def load(self, path):
        '''
        Args:
              path (str) : Path to the model weights file
        '''
        
        stateDict = torch.load(path, map_location = self.device)
        self.model.load_state_dict(stateDict)
        self.model.to(self.device)
        self.model.eval()
        
        return self