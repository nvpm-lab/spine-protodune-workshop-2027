# DUNE SPINE Workshop 2026

This repository contains all necessary resources to participate in the 2026 SPINE workshop organized for the DUNE reconstruction groups (ND + FD, and their respective prototypes). This workshop aims to train new comers to use [SPINE](https://github.com/DeepLearnPhysics/spine), our machine-learning-based particle imaging detector reconstruction chain. You can find the workshop agenda [here](https://indico.cern.ch/event/1581241/timetable/#20260202).

## Software environment

This material is written for **SPINE 1.5.x** and has been tested with **SPINE 1.5.8**. The simplest way to get a matching environment (SPINE, PyTorch, ROOT, LArCV, Jupyter) is the official SPINE container, `ghcr.io/deeplearnphysics/spine:1.5.8`.

Some notes below:

* The image is fairly large (multiple GBs). Please download in advance if you are using it locally. It can be used in both NVIDIA GPU and CPU running mode of our software.
* We assume basic knowledge about _software containers_. If you are learning for the first time, we recommend to use/learn about `Apptainer` ([website](https://apptainer.org/docs/user/latest/)) instead of `Docker`.

With Apptainer:
```shell
$ apptainer pull spine_1.5.8.sif docker://ghcr.io/deeplearnphysics/spine:1.5.8
$ apptainer exec --env PYTHONNOUSERSITE=1 --bind /path/to/workshop/folder/ spine_1.5.8.sif bash
```
At S3DF the image is already available as `/sdf/data/neutrino/images/spine_v1-5-8.sif`.

With Docker:
```shell
$ docker pull ghcr.io/deeplearnphysics/spine:1.5.8
$ docker run -it ghcr.io/deeplearnphysics/spine:1.5.8 bash
```

At NERSC:
```shell
$ shifterimg pull ghcr.io/deeplearnphysics/spine:1.5.8
$ salloc --nodes 1 --qos shared_interactive --time 00:30:00 --constraint gpu --gpus 1 --account=m5252 --image=ghcr.io/deeplearnphysics/spine:1.5.8 shifter /bin/bash
```

> **Check which SPINE you are running.** A SPINE previously installed with `pip install --user` lives in `~/.local` and takes precedence over the one in the container. Run `python3 -c "import spine; print(spine.__version__, spine.__file__)"`; if it is not 1.5.x, set `PYTHONNOUSERSITE=1` (as in the Apptainer command above).

## Resources

1. The *configuration files* are packaged with this repository.

2. The *data files* are found automatically by the notebooks at NERSC and S3DF:
    - NERSC: `/global/cfs/cdirs/m5252/dune/spine/workshop/{larcv,reco}/`
    - S3DF: `/sdf/data/neutrino/public_html/spine/workshop/{larcv,reco}/`

   Anywhere else, download the files you need into a directory containing `larcv/` and `reco/` subdirectories and set `SPINE_WORKSHOP_DIR` to that directory. They are public:
    - [Small LArCV files](https://s3df.slac.stanford.edu/data/neutrino/spine/workshop/larcv/): generic, ND-LAr, 2x2, FSD, DUNE FD-HD 10kt-1x2x6, ProtoDUNE-SP, ProtoDUNE-HD, ProtoDUNE-VD
    - [Small reconstructed HDF5 files](https://s3df.slac.stanford.edu/data/neutrino/spine/workshop/reco/): generic, ND-LAr, 2x2, FSD, DUNE FD-HD 10kt-1x2x6, ProtoDUNE-VD

   HDF5 files produced with older versions of SPINE generally cannot be read by 1.5.x.

3. The *network weights* for the inference tutorial are at S3DF under `/sdf/data/neutrino/public_html/spine_workshop/weights/`. Anywhere else, download [generic_snapshot-4999.ckpt](https://s3df.slac.stanford.edu/data/neutrino/spine_workshop/weights/generic_snapshot-4999.ckpt) and set `SPINE_WORKSHOP_WEIGHTS` to its path.

## Jupyter notebooks

In this we briefly summarize how to setup a Jupyter notebook with the necessary dependencies to run SPINE. There are three options for DUNE collaborators:
* NERSC: This is the option we will use throughout this workshop, everyone should be using this
* EAF: This is FNAL's system, every DUNE collaborator should have access to this (good longer-term solution)
* Local: If you have a GPU on your laptop (or not!) you can run all (most!) of the notebooks presented in this workshop locally

### NERSC

Everyone participating in this workshop should have access to GPUs through NERSC, under project `m5252`. If you do not, please reach out to [Francois](mailto:drielsma@slac.stanford.edu).

The instructions to set up the `apptainer` container as a Jupyter kernel can be found here: [https://docs.nersc.gov/services/jupyter/how-to-guides/#shifter](https://docs.nersc.gov/services/jupyter/how-to-guides/#shifter)

Go to the NERSC Jupyter portal: [https://jupyter.nersc.gov/hub/home](https://jupyter.nersc.gov/hub/home)

### EAF

All DUNE collaborators should also have access to the **Elastic Analysis Facility (EAF)** at FNAL, equipped with GPUs. Here are some basic instructions to set things up.

Go to the EAF portal: [https://eaf.fnal.gov](https://eaf.fnal.gov)
* This requires FNAL VPN or being on-site
* See [https://eafdocs.fnal.gov/master/index.html](https://eafdocs.fnal.gov/master/index.html) for some basic documentation
* Choose FIFE/Neutrinos from the options
  * This will have the usual `/exp/dune/` file system mounted, similar to using the GPVM nodes

Run (in a terminal):
```bash
conda create --name apptainer-env apptainer
```
* This creates a conda environment which has `apptainer` installed. This is necessary as `apptainer` is needed to open the image which has the SPINE dependency configured

Create a new python kernel with
```bash
python -m ipykernel install --name spine-apptainer-kernel --display-name "SPINE Apptainer" --user
```

In the newly created `~/.local/share/jupyter/kernels/spine-apptainer-kernel` directory add the `run_kernel.sh` and `kernel.json` files as shown here:

`run_kernel.sh`
```bash
#!/bin/bash

source ~/.bashrc
conda activate apptainer-env
apptainer exec --bind /exp/dune/data/users \
               --bind ~ \
               --env "LD_PRELOAD=\"\"" \
               --env "LC_ALL=C.UTF-8" \
               --env "PYTHONNOUSERSITE=1" \
               --nv /path/to/spine_1.5.8.sif python -m ipykernel $@

conda deactivate
```

`kernel.json`
```json
{
  "argv": [
    "~/.local/share/jupyter/kernels/spine-apptainer-kernel/run_kernel.sh",
    "-f",
    "{connection_file}"
  ],
  "display_name": "SPINE Apptainer",
  "language": "python"
}
```

**You should now be able to start a notebook with the SPINE Apptainer kernel and run SPINE!**

### Local

Most of the notebooks can be run strictly on CPU. The following notebooks will run significantly slower on CPU, however:
- Training/validation notebook
- Inference and HDF5 file making notebook

For all other notebooks, you can run them locally, provided that you download:
- Apptainer/docker container
- Necessary data
- [SPINE 1.5.x](https://github.com/DeepLearnPhysics/spine)

* [Ask Francois](mailto:drielsma@slac.stanford.edu) for questions or a request for a separate tutorial if interested.
