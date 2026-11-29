# FM Modulation and Demodulation Using PLL in MATLAB

**Author:** Chetan Kumar Kenche  
**Institution:** IIT Guwahati  
**Date:** 29 November 2026

## Overview

This project demonstrates **frequency modulation (FM)** and **PLL-based demodulation** in MATLAB. A 500 Hz sinusoidal message signal modulates a 10 kHz carrier using an FM modulator (`fmod.m`). The modulated waveform is then applied to a simple software phase-locked loop (`spll.m`) that uses a multiplier phase detector, a first-order Butterworth low-pass loop filter, and a voltage-controlled oscillator (VCO). The recovered baseband signal is obtained from the loop filter output after DC removal and normalization.

The repository includes waveform plots, numerical error analysis, and commented MATLAB source code designed to make the signal flow easy to understand.

This is a **behavioral simulation** intended for learning and demonstration. It is not a hardware or transistor-level implementation.

## Key results

| Parameter | Result |
|---|---:|
| Message frequency | 500.00 Hz |
| Carrier frequency | 10 kHz |
| Sampling frequency | 40 kHz |
| Number of samples | 5000 |
| Mean square error (MSE) | 0.005484 |
| Root mean square error (RMSE) | 0.074051 |
| Mean absolute error (MAE) | 0.056023 |
| Correlation between original and recovered message | 0.997437 |

The high correlation and low error values indicate that the PLL successfully recovers the original 500 Hz message from the FM waveform.

## System architecture

```mermaid
flowchart LR
    MSG[Message signal<br>500 Hz sine wave] --> MOD[FM Modulator<br>fmod.m]
    MOD --> FM[FM waveform<br>10 kHz carrier]
    FM --> PD[Phase detector<br>Multiplier]
    PD --> LF[Loop filter<br>1st-order Butterworth LPF]
    LF --> VCO[VCO]
    VCO --> FB[Feedback signal]
    FB --> PD
    LF --> POST[DC removal and normalization]
    POST --> REC[Recovered message]
```

## MATLAB files and their roles

- **`fmod.m`**: Generates the FM waveform from the message signal.
- **`spll.m`**: Implements the PLL demodulator using a phase detector, low-pass filter, integrator behavior and VCO.
- **`test.m`**: Main driver script that creates the message, performs modulation/demodulation, plots figures, and computes numerical error metrics.

## Simulation parameters

| Parameter | Symbol | Value |
|---|---|---:|
| Number of samples | `N` | 5000 |
| Sampling frequency | `Fs` | 40,000 Hz |
| Sampling interval | `Ts` | 25 µs |
| Carrier frequency | `fc` | 10,000 Hz |
| Message frequency | `TestFreq` | 500 Hz |
| Phase detector gain | `PD_GAIN` | 2.0 |
| Loop filter gain | `LF_GAIN0` | 1.0 |
| Additional LPF scaling | `LF_GAIN1` | 1.0 |
| VCO center frequency | `VCO_FC` | 10,000 Hz |
| VCO gain | `VCO_GAIN` | 50,000 rad/s/V |
| VCO amplitude | `VCO_AMP` | 1.0 |
| Loop filter cutoff | `f_cutoff` | 1,000 Hz |

## Mathematical model

### 1. Message signal

The message signal is a sinusoid:

$$
 m(t)=\sin(2\pi f_m t), \qquad f_m=500\text{ Hz}
$$

### 2. FM modulation

The FM signal generated in `fmod.m` is

$$
 s_{FM}(t)=A_c \cos\left(2\pi f_c t + 2\pi k_f \sum m[n]\right)
$$

where:
- $A_c$ is the carrier amplitude,
- $f_c$ is the carrier frequency,
- $k_f$ is the modulation sensitivity,
- the cumulative sum provides the discrete-time equivalent of phase integration.

In the provided run, the script uses:

```matlab
fmmsg = fmod(msg, fc, Fs, 1.0, 0.05);
```

### 3. PLL phase detector

The phase detector multiplies the incoming FM signal and the VCO output:

$$
 v_{pd}[n] = K_{pd}\, s_{in}[n] \, v_{vco}[n]
$$

This produces a low-frequency term related to the phase/frequency error and a high-frequency mixing term.

### 4. Loop filter

A first-order Butterworth low-pass filter is designed with a 1 kHz cutoff frequency. In difference-equation form used by the code:

$$
 u_f[n] = G_0\left(b_0 v_{pd}[n] + b_1 v_{pd}[n-1] - a_1 u_f[n-1]\right)
$$

followed by:

$$
 u_f[n] = u_f[n] \cdot G_1
$$

where $b_0$, $b_1$, and $a_1$ are obtained from MATLAB's Butterworth filter design.

### 5. VCO update

The PLL updates the VCO phase sample by sample:

$$
 \Delta\phi_{vco}[n] = 2\pi f_{vco}T_s + K_{vco}u_f[n-1]T_s
$$

$$
 \phi_{vco}[n] = \phi_{vco}[n-1] + \Delta\phi_{vco}[n]
$$

$$
 v_{vco}[n] = A_{vco}\cos(\phi_{vco}[n])
$$

The phase is wrapped to keep it within $0$ to $2\pi$.

### 6. Message recovery and error analysis

The demodulated waveform is taken from the loop filter output after post-processing:

1. Remove DC offset,
2. Normalize amplitude,
3. Compare with the original message.

Error signal:

$$
 e[n] = m[n] - \hat{m}[n]
$$

Performance metrics:

$$
\mathrm{MSE}=\frac{1}{N}\sum e[n]^2,
\qquad
\mathrm{RMSE}=\sqrt{\mathrm{MSE}},
\qquad
\mathrm{MAE}=\frac{1}{N}\sum |e[n]|
$$

The correlation coefficient between the original and recovered message is also reported.

## Simulation results

### Figure 1 — FM signal and loop filter output

![FM signal and loop filter output](Results/01_FM_and_Loop_Filter.png)

The upper subplot shows the FM waveform. The lower subplot shows the loop filter output, which contains the slowly varying baseband information recovered by the PLL.

### Figure 2 — FM signal and phase detector output

![FM signal and phase detector output](Results/02_FM_and_Phase_Detector.png)

The phase detector output contains both useful low-frequency information and high-frequency mixing components. The loop filter suppresses the undesired high-frequency term.

### Figure 3 — FM signal and VCO output

![FM signal and VCO output](Results/03_FM_and_VCO_Output.png)

The VCO output tracks the incoming FM waveform. This shows that the PLL is following the instantaneous frequency variations of the modulated signal.

### Figure 4 — PLL integrator output

![PLL integrator output](Results/04_PLL_Integrator_Output.png)

This plot shows the internal accumulated control action of the PLL. It reflects how the loop continuously adjusts the VCO to remain locked to the input FM signal.

### Figure 5 — Original message, recovered message and demodulation error

![Original, recovered and error signals](Results/05_Demodulation_Error_Analysis.png)

The recovered message follows the original 500 Hz sine wave closely. The remaining error is small and oscillatory, which is consistent with the non-ideal ripple present in the simple behavioral PLL implementation.

### Complete results archive

| Figure | Description |
|---|---|
| [01](Results/01_FM_and_Loop_Filter.png) | FM waveform and loop filter output |
| [02](Results/02_FM_and_Phase_Detector.png) | FM waveform and phase detector output |
| [03](Results/03_FM_and_VCO_Output.png) | FM waveform and VCO tracking output |
| [04](Results/04_PLL_Integrator_Output.png) | PLL integrator output |
| [05](Results/05_Demodulation_Error_Analysis.png) | Original message, recovered message and demodulation error |

[View the MATLAB Command Window output](Results/Command_Window_Output.txt).

## Requirements and execution

### Software requirements

- MATLAB
- Signal Processing Toolbox (`butter`)
- A MATLAB release supporting `sgtitle` and `yline` (R2018b or newer recommended)

### How to run

1. Download or clone this repository.
2. Open MATLAB and set the **Current Folder** to the repository root.
3. Run the main file:

   ```matlab
   test
   ```

4. MATLAB generates five figures and prints the demodulation performance metrics in the Command Window.

## Repository structure

```text
FM-Modulation-Demodulation-PLL-MATLAB/
├── fmod.m                      # FM modulator
├── spll.m                      # PLL-based demodulator
├── test.m                      # Main simulation and analysis script
├── README.md                   # Project documentation
├── .gitignore                  # MATLAB autosave/cache exclusions
└── Results/
    ├── 01_FM_and_Loop_Filter.png
    ├── 02_FM_and_Phase_Detector.png
    ├── 03_FM_and_VCO_Output.png
    ├── 04_PLL_Integrator_Output.png
    ├── 05_Demodulation_Error_Analysis.png
    └── Command_Window_Output.txt
```

## Scope and limitations

- This project demonstrates one modulation case: a 500 Hz sinusoidal message on a 10 kHz carrier.
- The demodulator is a simple software PLL intended for learning, not an optimized communication receiver.
- The FM modulator uses a discrete cumulative sum rather than a fully scaled continuous-time integral, so the modulation constant is interpreted within this simulation framework.
- Noise, channel distortion, capture range, lock range and robustness to parameter variation are not characterized in this repository.
- The code was intentionally kept functionally unchanged from the user's final version; only explanatory comments were added for readability.

## Applications

FM modulation and PLL-based demodulation are used in analog communication systems, radio receivers, carrier synchronization and frequency-tracking circuits. This repository serves as a compact educational example of how a PLL can be used as an FM demodulator in MATLAB.
