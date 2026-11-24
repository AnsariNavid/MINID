# MINID: Mixed Integer Neural Inverse Design

**Inverse design with neural surrogate models, discrete decisions, and measurable optimality.**

Research code for **Mixed Integer Neural Inverse Design** by **Navid Ansari, Hans-Peter Seidel, and Vahid Babaei**. Published in *ACM Transactions on Graphics*, 41(4), Article 151, 2022, and presented at **SIGGRAPH 2022**.

[Paper](https://doi.org/10.1145/3528223.3530083) · [Open-access PDF](https://aidam.mpi-inf.mpg.de/data/pdfs/minid.pdf) · [arXiv](https://arxiv.org/abs/2109.12888) · [Video](https://aidam.mpi-inf.mpg.de/data/videos/MINID.mp4)

## Overview

A forward model predicts how a design will perform. Inverse design asks the complementary question: **which design produces a desired performance while satisfying the constraints of the application?** These constraints can involve continuous parameters, discrete material choices, fabrication limits, or obstacle avoidance.

MINID uses the piecewise linear structure of neural networks with ReLU activations to express this problem as a **mixed-integer linear program (MILP)**. The formulation combines the trained network with design constraints and allows a solver to search for a design while tracking its optimality gap.

The paper develops four complementary capabilities:

- **Neural inverse design:** optimize a design against a target response, with solver bounds that quantify solution quality.
- **Combinatorial design:** incorporate material selection and integer fabrication parameters directly into the optimization.
- **Hybrid optimization:** combine neural adjoint (NA) search with MILP bounds for larger, non-combinatorial problems.
- **Robustness analysis:** evaluate worst-case changes in predicted performance under prescribed fabrication perturbations.

Optimality and robustness certificates apply to the **trained neural surrogate, specified domain and constraints, and solver tolerances**. Their use in a physical application also depends on the accuracy of the surrogate.

## Experiments and repository layout

The experiments use **MATLAB, YALMIP, and Gurobi** for mixed-integer optimization, and **Python/PyTorch** for training, weight export, and neural adjoint baselines.

| Experiment | Directory | Paper section | `main.m` experiment option |
| --- | --- | --- | --- |
| Spectral separation with 4 or 44 inks | [`Spectral separation/`](Spectral%20separation/) | 4.1 | **10**: 4 inks; **11**: 44 inks |
| Soft robot inverse kinematics with obstacle constraints | [`Softrobot/`](Softrobot/) | 4.2 | **6** |
| Material selection and spectral inversion | [`Inversion_and_selection/`](Inversion_and_selection/) | 4.3 | **3**: selection; **4**: inversion |
| Nanophotonic design with discrete shell thicknesses | [`Nano-Photonics/`](Nano-Photonics/) | 4.4.1 | **1**: rounded; **2**: integer-constrained |
| Contoning with discrete ink layers | [`Contoning/`](Contoning/) | 4.4.2 | **7**: rounded; **8**: integer-constrained |
| Hybrid MILP and neural adjoint optimization | [`MILP_NA_combination/`](MILP_NA_combination/) | 4.5 | **9** |
| Robustness of metasurface designs | [`Robustness/`](Robustness/) | 4.6 | **5** |

The root [`main.m`](main.m) provides the experiment and plotting menus. Shared Python utilities for datasets, network construction, training, evaluation, and export are in [`neural_network/`](neural_network/).

Within each experiment, `MILP/` contains optimization scripts, `MILP/Data/` holds MATLAB inputs and generated results, and `NN/` or `NA/` contains the corresponding Python workflow. The robustness Python code is in [`Robustness/NN and NA/`](Robustness/NN%20and%20NA/).

## Requirements

| Component | Purpose | Version information |
| --- | --- | --- |
| MATLAB | Optimization scripts and figures | No release pinned in the original README |
| [YALMIP](https://yalmip.github.io/tutorial/installation/) | Mixed-integer modeling | Original README records the **31 March 2021** release |
| [Gurobi](https://docs.gurobi.com/projects/optimizer/en/current/reference/matlab/setup.html) with a valid license and MATLAB interface | MILP solver | Original README records **9.01** |
| Python and PyTorch | Training, export, and NA baselines | Original PyTorch version: **1.7.1** |
| NumPy and SciPy | Arrays and MATLAB file interchange | Versions were not pinned |

Additional MATLAB toolboxes depend on the workflow: **Parallel Computing Toolbox** for worker pools, **Image Processing Toolbox** for several plots and the robustness convolution helpers, and **Symbolic Math Toolbox** for the spectral color conversion used by the gray-ramp plots. The single-target example below avoids these plotting and parallel steps.

For Python, use an isolated environment and a Python/NumPy/SciPy combination compatible with the selected PyTorch build. The [official instructions for previous PyTorch versions](https://pytorch.org/get-started/previous-versions/#v171) include 1.7.1 installation options. Compatibility with newer software versions needs to be checked for the chosen experiment.

## Getting started

### 1. Obtain the code and data

```bash
git clone https://github.com/AnsariNavid/MINID.git
cd MINID
```

The repository contains training datasets, selected PyTorch checkpoints, exported MATLAB network weights, and some precomputed bounds and results. Keep the directory structure intact: scripts use relative paths, and some training arrays are large. The spectral example below uses files already included in the repository.

### 2. Configure MATLAB

Install YALMIP and Gurobi, activate the Gurobi license, and configure its MATLAB interface. Replace the example paths with your local installation paths:

```matlab
repoRoot = '/absolute/path/to/MINID';
yalmipRoot = '/absolute/path/to/YALMIP';
gurobiMatlab = '/absolute/path/to/gurobi/platform/matlab';

addpath(genpath(yalmipRoot));
cd(gurobiMatlab);
gurobi_setup;
cd(repoRoot);

which sdpvar
which gurobi
```

Work from the appropriate experiment folder when running individual scripts. Several experiments define helpers with the same names, including `main_loop.m`, `loop_main.m`, and `SimpleNeuralNet.m`, so adding the entire repository recursively to the MATLAB path can select the wrong helper.

### 3. Solve one spectral target

This example calls the 44-ink solver directly with the supplied weights and neuron bounds. It avoids retraining, bound recomputation, and the full batch of targets.

```matlab
cd(fullfile(repoRoot, 'Spectral separation', '44-ink-net', 'MILP'));

load('Data/gray_spec_gt.mat', 'gray_spec');
load('Data/44ink_net_50_50_w_b.mat', 'w_numpy');
load('Data/lower_upper_bound_Ink_50_50.mat', ...
     'lower_bound_all', 'upper_bound_all');

targetSpectrum = double(gray_spec(1, :));
[predictedSpectrum, elapsedSeconds, inkCoverage] = main_loop( ...
    targetSpectrum, lower_bound_all, upper_bound_all, w_numpy);

l1Error = sum(abs(predictedSpectrum - targetSpectrum));
fprintf('Spectral L1 error: %.6g; solve time: %.2f s\n', ...
        l1Error, elapsedSeconds);
```

`inkCoverage` contains 44 design variables and `predictedSpectrum` contains 31 spectral samples. Inspect the solver termination status and optimality gap printed during the solve: the spectral error alone is not an optimality certificate. Runtime depends on the network, target, hardware, and solver settings.

## Running the experiments

From the repository root in MATLAB:

```matlab
cd('/absolute/path/to/MINID');
main
```

Select **1. Run Experiments**, then choose the experiment number in the table above. The root script generally runs bound tightening, optimization, and plotting in sequence. Review the reproduction notes below before launching a full experiment, particularly the worker settings and file paths.

Select **2. Generate Plots** to use existing result files. Its submenu has its own numbering. Some plot scripts require results from more than one optimization run, and several result files must first be generated.

For the 44-ink batch, after the single-target example, run `NN_MILP_parallel` from the same `MILP/` folder. It saves `Data/MILP_gray_ramp_50_50.mat`, containing predicted spectra, ink coverages, and solve times. The analogous 4-ink script saves `Data/MILP_grayramp.mat`.

### Training and exporting neural networks

Retraining is optional when using the supplied MATLAB weights. Run Python scripts **from their own directory**, where their datasets and checkpoints are expected. For example:

```bash
cd Contoning/NN
python main.py
```

For the shared `main.py` workflows, an existing `config.MODEL_NAME` checkpoint is loaded and exported; if it is absent, the script trains a model first. Training hyperparameters are in the adjacent `config.py`. Exports write to fixed filenames under `MILP/Data/`, so retain the supplied weights before replacing them with a retrained model.

| Workflow | Python entry points |
| --- | --- |
| Contoning | [`Contoning/NN/main.py`](Contoning/NN/main.py) and `config.py` |
| Nanophotonics | [`Nano-Photonics/NN/main.py`](Nano-Photonics/NN/main.py) and `config.py` |
| Soft robot | [`Softrobot/NN/main.py`](Softrobot/NN/main.py) and `config.py` |
| Material selection | [`Inversion_and_selection/NN/main.py`](Inversion_and_selection/NN/main.py); see the export mismatch below |
| Hybrid MILP and NA | [`MILP_NA_combination/NA/main.py`](MILP_NA_combination/NA/main.py) for training/export; [`NA.py`](MILP_NA_combination/NA/NA.py) for neural adjoint search |
| Robustness | [`metamaterial_forward.py`](Robustness/NN%20and%20NA/metamaterial_forward.py), [`Extract_model_w_b.py`](Robustness/NN%20and%20NA/Extract_model_w_b.py), and [`NA.py`](Robustness/NN%20and%20NA/NA.py) |
| Spectral separation | [`HalftoneToSpec.py`](Spectral%20separation/44-ink-net/NN/HalftoneToSpec.py) for 44-ink training; supplied MATLAB exports are available for both networks |

The shared training utilities select CUDA when available. Some legacy NA scripts explicitly allocate CUDA tensors and require adaptation for CPU execution. GPU-saved checkpoints may also need an explicit `map_location` when loaded on a CPU.

## Reproduction notes

The repository contains research scripts with experiment-specific assumptions. The following notes describe the current code and the preparation needed for broader reproduction; they do not affect the direct spectral example above.

<details>
<summary><strong>MATLAB paths, resources, and experiment outputs</strong></summary>

- **Worker and thread counts:** the Nano-Photonics and Contoning bound scripts request `parpool(128)`, and material selection requests 80 Gurobi threads. Adjust these values to the resources and licenses available on your machine. Reuse supplied bounds only with the corresponding model and design domain.
- **Bound-file paths:** the Contoning, 4-ink spectral, and hybrid bound scripts load weights by bare filename even though the files are in `Data/`. Use the `Data/` path; the Contoning and 4-ink scripts must also save their generated bounds there to match the inversion scripts.
- **Material selection:** the selection script writes `Data/ink_selection_6_inks.mat`. The separate inversion script generates `Data/MILP_map_approx_network.mat`, which `map2image.m` requires. That inversion currently uses fixed ink indices rather than loading the selection output.
- **Rounded and integer comparisons:** both the Nano-Photonics and Contoning plots require results from both branches. Validate neuron bounds over the domain of each comparison, including any continuous relaxation. Run the nanophotonic plot from `Nano-Photonics/` and explicitly load `MILP/Data/photonic_net_3_100_50_100_w_b.mat` to provide `w_numpy` for a standalone plot call. Its `SimpleNeuralNet.m` evaluates three affine layers while the current training configuration defines four; align the evaluator with the exported model before using it for rounded predictions or plots.
- **Soft robot plotting:** `plot_gen.m` references `SimpleNeuralNet`, which is not included in the Softrobot folder, and uses a machine-specific output path. Supply a helper matching the exported model and update the output location before generating the figure.
- **Robustness:** the root menu calls `sample_organizer.m`, while the tracked filename is [`sample_origanizer.m`](Robustness/MILP/sample_origanizer.m). Its paths and sample grouping also need adjustment: the solver saves 40 results to `Data/robustness_results.mat`, and the two groups occupy positions 1:20 and 21:40. The NA script writes `backprob_loss_NA.mat` in its own working folder; copy that output into `Robustness/MILP/Data/`, where the MATLAB plot expects it.
- **Hybrid result logs:** `read_MILP_log.m` reads archived logs from `Data/paper_result/`; new solver logs are written to `Data/`. Select the intended source and check the parser's row count and per-file array initialization before regenerating its plots.
- **Spectral figures on Unix:** the 4-ink plotting script uses a Windows-style helper path. Add `Spectral separation/44-ink-net/MILP/spectural transformation/` using `fullfile` on other platforms. Keep the directory spelling as stored in the repository.

</details>

<details>
<summary><strong>Python exports and model compatibility</strong></summary>

- **Material-selection export:** `Inversion_and_selection/NN/config.py` defines a network with four inputs, while its exporter writes to `MILP/Data/44ink_net_50_50_w_b.mat`, whose supplied model has 44 inputs. Resolve the model and output-file mismatch before running that trainer/exporter. The supplied 44-input weights can be used independently.
- **Spectral export helpers:** the legacy `Extract_model_w_b.py` scripts import a `layer_config_forward` module that is absent from their folders. Use the included MATLAB exports, or restore a matching model definition before exporting a new checkpoint.
- **Interchange format:** MATLAB scripts expect the parameter ordering, dimensions, and variable names used by their corresponding exports. Most fully connected models use `w_numpy`; the robustness model uses `w_b_model`. Keep the architecture, input normalization, exported weights, and neuron bounds consistent. Newer NumPy/SciPy combinations may require explicitly constructing an object array for the heterogeneous parameter shapes in `neural_network/utils.py`.

</details>

## Using MINID for another design problem

1. Train a piecewise linear surrogate mapping design parameters to the required performance quantities.
2. Export the weights and biases and specify the feasible design domain, including any integer or material-selection variables.
3. Compute valid neuron bounds for that model and domain, then adapt an existing MILP formulation with the required objective and constraints.
4. Solve the problem, retain the feasible solution and solver bounds, and validate the resulting design with the original simulator or experiment.

The [paper](https://doi.org/10.1145/3528223.3530083) describes the formulation, bound tightening, hybrid optimization, robustness analysis, and limitations as network size grows.

## Citation

If you use this work in your research, please cite:

```bibtex
@article{ansari2022minid,
  author    = {Ansari, Navid and Seidel, Hans-Peter and Babaei, Vahid},
  title     = {Mixed Integer Neural Inverse Design},
  journal   = {ACM Transactions on Graphics},
  year      = {2022},
  month     = jul,
  volume    = {41},
  number    = {4},
  articleno = {151},
  numpages  = {14},
  doi       = {10.1145/3528223.3530083},
  url       = {https://doi.org/10.1145/3528223.3530083}
}
```
