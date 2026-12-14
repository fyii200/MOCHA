# MOCHA: open-source software for quantitative AS-OCT analysis

<p align="center">
<img src="READMEfigures/logo.png" alt="logo" width="200"/>
</p>

**MOCHA** *(**M**ultipurpose **O**cular **C**haracteristics & **H**ealth **A**nalyser)* is a free, open-source desktop application designed to extract a wide range of quantitative features from anterior segment optical coherence tomography (AS-OCT) scans. It features a user-friendly graphical user interface (GUI) and currently offers two workflows, or "modes": a fully automatic primary mode for analysing standard-view B-scans and a semi-automatic ancillary mode for ciliary muscle (CM) analysis. The software automatically delineates anatomical boundaries and localises the scleral spur using deep learning (DL) and classical image processing pipelines, with interactive tools available for manual refinement when needed. 

A detailed description of MOCHA is available here ([preprint](https://doi.org/10.64898/2026.12.10.26369468)).

The animations below show both modes in action (left/top: primary mode). Note that manual CM boundary refinement is expected to be required in ancillary mode due to the use of few-shot segmentation in the pipeline. The software extracts the following quantitative features:

-   Primary mode: Central corneal thickness, anterior/posterior corneal arc length, anterior chamber depth, lens vault, angle opening distance (AOD), trabecular-iris space area (TISA), iris area, iris curvature, spur-to-spur distance and pupil diameter. *Batch processing is supported in this mode.*

-   Ancillary mode: CM thickness, anterior CM arc length, scleral thickness, anterior scleral arc length, AOD and TISA.

<p align="center">
<img src="READMEfigures/primary.gif" alt="primary" width="400"/> 
<img src="READMEfigures/ancillary.gif" alt="ancillary" width="400"/>
</p>

------------------------------------------------------------------------

MOCHA also supports refraction correction via raytracing (image dewarping), which may be required depending on the imaging device and acquisition protocol. The animations below show how each surface boundary shifts as the refractive indices of relevant structures are gradually reduced to 1 in both modes.

<p align="center">
<img src="READMEfigures/RIprimary.gif" alt="RIprimary" width="400"/> 
<img src="READMEfigures/RIancillary.gif" alt="RIancillary" width="400"/>
</p>

## Table of contents

-   [Directory structure](#directory-structure)
-   [Installation](#installation)
-   [Getting started](#getting-started)
-   [Input file formats](#input-file-formats)
-   [Outputs](#outputs)
-   [GUI](#gui)
-   [OS compatibility](#os-compatibility)
-   [GPU acceleration](#gpu-acceleration)
-   [Support](#support)
-   [Updates](#updates)
-   [Cite](#cite)

## Directory structure

<details>

<summary><strong>Click to expand</strong></summary>

``` text
MOCHA/
├── MOCHA.mlapp                                    # Main MATLAB App Designer GUI file
├── +DL/                                           # Deep learning module for corneoscleral + iris segmentation, scleral spur localisation and few-shot ciliary muscle segmentation
│   ├── loadModels.m
│   ├── segment.m
│   ├── locateSS.m
│   ├── postprocess.m
│   ├── getCurves.m
│   ├── extractSupportSetFeatures.m
│   └── fewShotSegmentCM.m
├── +utils/                                        # Image preprocessing, boundary extraction, manual boundary refinement tools, refraction correction and miscellaneous GUI-related scripts
│   ├── +anatomy/
│   │   ├── cutCORmaskToSS.m
│   │   ├── getIrisBasedSSpts.m
│   │   ├── getSSandPVLpts.m
│   │   └── getSSlaterality.m
│   ├── +boundary/
│   │   ├── extractSurfBoundaryPts.m
│   │   ├── extractIrisBoundaryPts.m
│   │   ├── detectLensUp.m
│   │   ├── detectCLup.m
│   │   ├── fitNonCMcurves.m
│   │   ├── fitCMcurves.m
│   │   └── updateIrisPts.m
│   ├── +refine/
│   │   ├── clickCorrect.m 
│   │   ├── dragCorrect.m
│   │   └── drawCurves.m
│   ├── filesFinder.m
│   ├── imgReader.m
│   ├── clear.m
│   ├── preprocess.m
│   ├── refractionCorrection.m
│   ├── checkDetectionFailures.m
│   ├── updatePlot.m
│   └── getHeader.m
├── +metrics/                                      # Scripts for extracting various quantitative features
│   ├── getACD.m                                   
│   ├── getApexIdx.m
│   ├── getCCT.m
│   ├── getCMT.m
│   ├── getCORarcLength.m
│   ├── getIrisArea.m
│   ├── getIrisCurv.m
│   ├── getLV.m
│   ├── getPD.m
│   ├── getSSD.m
│   ├── getST.m
│   ├── getThks.m
│   └── getTISAandAOD.m
├── CMsupportSet/                                  # Reference ciliary muscle B-scans and corresponding ciliary muscle masks for few-shot segmentation
│   ├── images/
│   │   ├── 0D_Scan_1.png
│   │   ├── 0D_Scan_10.png
│   │   ├── 5D_Scan_1.png
│   │   └── 5D_Scan_10.png
│   └── masks/
│       ├── 0D_Scan_1.png
│       ├── 0D_Scan_10.png
│       ├── 5D_Scan_1.png
│       └── 5D_Scan_10.png
├── DLtrainScripts/                                # Scripts used to train the segmentation and scleral spur localisation models
│   ├── config.py
│   ├── dataset.py
│   ├── model.py
│   ├── utils.py
│   ├── train.py
│   └── main.sh
├── weights/                                       # Deep learning model weights; see "Releases"
├── READMEfigures/                                 # README figures
│   ├── logo.png
│   ├── GUI.png
│   ├── primary.gif
│   ├── RIprimary.gif
│   ├── ancillary.gif
│   └── RIancillary.gif
├── LICENSE
└── README.md
```

</details>

## Installation

MOCHA is easy to set up and run locally. A single [installer](https://github.com/fyii200/MOCHA/releases/tag/v1.3.0) (`MOCHA_installer.exe` for Windows or `MOCHA_installer.app` for macOS) bundles all dependencies, including the trained DL models, and handles the entire installation process.

**Note:** The first time you run MOCHA after installation, it must complete several setup tasks in the background (e.g. unpacking and caching files). This can make MOCHA appear unresponsive: for example, taking much longer to launch or showing no immediate change after clicking buttons (e.g. loading input files). **This is expected, especially on macOS, so allow time for it to respond after each GUI interaction.** Session initialisation should be much faster on subsequent runs.

## Getting started

Please refer to [GUI](#gui) for information on the various GUI elements mentioned below.


### Settings

MOCHA defaults to primary mode whenever you start a new session. To start the analysis:

1.  **[Required]** Click `Input` to select the folder containing your input B-scans. MOCHA will automatically scan and load all compatible files.

2.  **[Optional]** By default, the output folder is created at the same directory level as the input folder. Click `Output` to choose a different location.

3.  **[Optional]** Go to `Settings` and select:

    -- `Ciliary muscle` to switch to ancillary mode

    -- `Auto crop` or `Manual crop` if cropping is required (default: skip cropping)

    -- `Refraction correction` if required (default: not applied)

    -- `Contact lens worn?` if a contact lens is present and you need to correct for its refractive index (default: not worn)

### Workflows

In primary mode, you can process the loaded B-scans:

1.  Individually: `Detect` -\> [optional boundary refinement: `Guide`, `Drag` or `Draw`] -\> `Measure` -\> `Save`
2.  Fully automatically (batch processing): Click the red double gear-icon in the toolbar

In ancillary mode, you can only process the loaded B-scans individually:

1.  `Detect` -\> adjust CM segmentation binarisation threshold -\> `Guide`, `Drag` or `Draw` -\> `Measure` -\> `Save`
2.  `Draw` -\> `Guide` or `Drag` -\> `Measure` -\> `Save`

## Input file formats
MOCHA supports DICOM, PNG and JPG formats. However, DICOM is the preferred format because it contains pixel spacing metadata (mm/pixel), which enable parameters including TISA and AOD to be measured at specific physical distances (e.g. 0.5mm) from the scleral spur.

## Outputs
MOCHA outputs an Excel spreadsheet and visualisations of the extracted features (saved in `MOCHAoutput/AS-primary` for primary mode or `MOCHAoutput/AS-CM` for ancillary mode). The table below summarises the contents of the spreadsheet.

<details>

<summary><strong>Click to expand</strong></summary>

| Variable | Mode | What it represents |
|------------------------|------------------------|------------------------|
| `imagePath` | Both | Full path to the input image (B-scan) |
| `cropped` | Both | yes/no indicating whether the image was cropped during preprocessing |
| `imageHeight, imageWidth` | Both | Image height and width in pixels (cropped dimensions if `cropped` = yes) |
| `SSleftX, SSleftY` | Primary | X- and y-coordinates of the left scleral spur within the cropped image (if `cropped` = yes) or the original image (if `cropped` = no); note that laterality refers to position within the image |
| `SSrightX, SSrightY` | Primary | X- and y-coordinates of the right scleral spur within the cropped image (if `cropped` = yes) or the original image (if `cropped` = no); note that laterality refers to position within the image |
| `SSx, SSy` | Ancillary | X- and y-coordinates of scleral spur within the cropped image (if `cropped` = yes) or the original image (if `cropped` = no) |
| `unit` | Both | Unit of measurement: mm or mm<sup>2</sup> if pixel spacing info is available; otherwise, pixels |
| `AODloc` (controlled by `Angle reference` in `Tools`) | Primary | Location relative to the scleral spur at which `AOD`/`leftAOD`/`rightAOD` is measured and up to which `TISA`/`leftTISA`/`rightTISA` is calculated (expressed in mm if pixel spacing info is available; otherwise, as a decimal proportion of `postCorneaLength`) |
| `antCorneaLength, postCorneaLength` | Primary | Arc length of the anterior and posterior corneal boundaries, expressed in mm or pixels |
| `CCTapex` | Primary | Central corneal thickness measured at the anterior corneal apex, expressed in mm or pixels |
| `leftAOD, rightAOD` | Primary | Left- and right-side angle opening distance, measured at `AODloc` and expressed in mm or pixels; note that laterality refers to position within the image |
| `AOD` | Ancillary | Angle opening distance, measured at `AODloc` and expressed in mm or pixels; not measured when pixel spacing info is unavailable |
| `leftTISA, rightTISA` | Primary | Left-and right-side trabecular-iris space area, calculated up to `AODloc` and expressed in mm<sup>2</sup> or pixels; note that laterality refers to position within the image |
| `TISA` | Ancillary | Trabecular-iris space area, calculated up to `AODloc` and expressed in mm<sup>2</sup> or pixels; not measured when pixel spacing info is unavailable |
| `ACD` | Primary | Anterior chamber depth, expressed in mm or pixels |
| `LV` | Primary | Anterior lens vault, expressed in mm or pixels |
| `SSD` | Primary | Spur-to-spur distance, expressed in mm or pixels |
| `PD` | Primary | Pupil diameter, expressed in mm or pixels |
| `leftIrisArea, rightIrisArea` | Primary | Left and right iris area, expressed in mm<sup>2</sup> or pixels; note that laterality refers to position within the image |
| `leftIrisCurv, rightIrisCurv` | Primary | Left and right iris curvature, expressed in mm or pixels; note that laterality refers to position within the image |
| `CMlength` | Ancillary | Arc length of the anterior boundary of ciliary muscle, expressed in mm or pixels |
| `CMT25p, CMT50p, CMT70p` | Ancillary | Ciliary muscle thickness measured at 25%, 50% and 75% of `CMlength` from the scleral spur |
| `CMT1mm, CMT2mm, ... CMT7mm` | Ancillary | Ciliary muscle thickness measured at 1mm, 2mm ... up to a maximum of 7mm from the scleral spur; not measured when pixel spacing info is unavailable |
| `SClength` | Ancillary | Arc length of the anterior scleral boundary, expressed in mm or pixels |
| `SCT25p, SCT50p, SCT75p` | Ancillary | Scleral thickness measured at 25%, 50% and 75% of `SClength` from the scleral spur |
| `SCT1mm, SCT2mm, ... SCT7mm` | Ancillary | Scleral thickness measured at 1mm, 2mm ... up to a maximum of 7mm from the scleral spur; not measured when pixel spacing info is unavailable |
| `RIcorrection` | Both | yes/no: whether refraction correction was applied |
| `cornea_n` | Both | Refractive index of the cornea (applicable only when `RIcorrection` is yes) |
| `AH_n` | Both | Refractive index of the aqueous humour (applicable only when `RIcorrection` is yes) |
| `CL_n` | Both | Refractive index of the contact lens (applicable only when `RIcorrection` is yes and contact lens checkbox is selected); value = 1 when contact lens checkbox is not selected |
| `CM_n` | Ancillary | Refractive index of the ciliary muscle (applicable only when `RIcorrection` is yes) |
| `SC_n` | Ancillary | Refractive index of the sclera (applicable only when `RIcorrection` is yes) |
| `detectionFailures` | Both | String describing any detection (delineation) failures |

</details>

## GUI
<p align="center">
<img src="READMEfigures/GUI.png" alt="GUI" width="800"/>
</p>

<details>

<summary><strong>Click to expand</strong></summary>

1.  **Files panel**

    *Input*/*Output button*: Select the input and output directories.

    *List box*: Displays all loaded image files.

    *Numeric spinner*: Selects the slice number when multiple B-scans are stacked.

2.  **Toolbar (left to right)**

    *Restart button*: Refreshes the figure display area.

    *Rotate button*: Rotates the B-scan in 90-degree increments.

    *Reset button*: Resets all variables to their default values.

    *Finetune button*: Allows the user to create their own ciliary muscle support set (B-scans + corresponding ground-truth masks).

    *Batch-process button*: Automatically analyses all loaded B-scans in primary mode (*Detect + Measure + Save*).

3.  **Tools panel**

    *Detect button*: Automatically delineates relevant anatomical boundaries and fits second-dgeree polynomial curves to the extracted surface boundaries, except for the iris.

    *Measure button*: Extracts quantitative features.

    *Save button*: Exports results to an Excel spreadsheet

    *Guide button*: Manual boundary refinement via mouse clicks

    *Drag button*: Manual boundary refinement via draggable waypoints.

    *Draw button*: Manual tracing of a given boundary and manual marking of scleral spur location.

    *Boundary checkboxes*: Display or hide specific boundaries *(note: boundaries shown pertain to primary mode)*. During manual boundary refinement using *Guide*, deselecting a boundary temporarily disables changes to that boundary (useful when correcting boundaries in close proximity).

    *Numeric slider*: Adjusts the ciliary muscle segmentation binarisation threshold (enabled only in ancillary mode).

4.  **Settings panel**

    *Radio buttons*: Select the crop option (defaults to *Skip cropping*).

    *Ciliary muscle* checkbox: Enables ancillary mode.

    *Contact lens* checkbox: Indicates the presence of a contact lens.

    *Refraction correction* checkbox: Indicates whether refraction correction is required (defaults to none).

    *Numeric spinners*: Adjust the refractive indices when refraction correction is enabled (note: `Angle reference` = `AODloc` in the Excel spreadsheet; see [Outputs](#outputs))

5.  **Results panel**

    *Table:* Displays the extracted AS-OCT features after clicking *Measure*

</details>

## OS compatibility
MOCHA currently runs on Windows and macOS but not on Linux.

## GPU acceleration
MOCHA relies on MATLAB's `dlarray` and `gpuArray` functions to move input images to the GPU when `canUseGPU` indicates that a supported device is available. However, due to [MATLAB GPU computing requirements](https://uk.mathworks.com/help/parallel-computing/gpu-computing-requirements.html), only NVIDIA CUDA-enabled GPUs are supported as of R2026a. On macOS or machines without a CUDA-enabled GPU, processing automatically falls back to CPU.

## Support
MOCHA is an evolving software suite with additional functions/features planned for future releases. If you use the software and encounter any issues/bugs or have any suggestions/requests, please drop me an email!

[fabian.yii\@cityu-dg.edu.cn](mailto:fabian.yii@cityu-dg.edu.cn)

## Updates
 **2026-12-08:** Initial public release of MOCHA (v1.3.0).
 

## Cite
If you use this software or any part of its codebase, please consider citing:

**APA format**
```
Yii, F., & Lee, J. (2026). MOCHA: Open-source software for quantitative analysis of anterior segment optical coherence tomography. medRxiv. https://doi.org/10.64898/2026.12.10.26369468
```

**or BibTeX**
```
@article {Yii2026.12.10.26369468,
	author = {Yii, Fabian and Lee, Jeongmin},
	title = {MOCHA: open-source software for quantitative analysis of anterior segment optical coherence tomography},
	elocation-id = {2026.12.10.26369468},
	year = {2026},
	doi = {10.64898/2026.12.10.26369468},
	publisher = {Cold Spring Harbor Laboratory Press},
	URL = {https://www.medrxiv.org/content/early/2026/12/13/2026.12.10.26369468},
	eprint = {https://www.medrxiv.org/content/early/2026/12/13/2026.12.10.26369468.full.pdf},
	journal = {medRxiv}
}
```
