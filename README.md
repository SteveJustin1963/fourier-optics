# EM Wave Focusing and Airy Pattern Simulation

This project provides a comprehensive analytical and numerical look at how electromagnetic (EM) waves focus through a circular lens. It bridges the gap between theoretical physics (Fourier Optics) and numerical simulation.

---

## Why: The Physics of the Airy Disk

When a plane wave passes through a circular lens, it doesn't focus to an infinitely small point. Due to the wave nature of light, the lens aperture clips the wavefront, causing **diffraction**.

### Key Concepts
* **Fourier Optics:** A thin lens acts as a natural Fourier Transform engine. It maps spatial coordinates from the lens plane to spatial frequencies at the focal plane.
* **The Airy Pattern:** The Fourier transform of a circular "top-hat" aperture is a first-order Bessel function. When squared to find intensity, this creates the **Airy Pattern**: a bright central spot surrounded by concentric rings.
* **The Resolution Limit:** This simulation demonstrates the **Rayleigh Criterion**, which defines the minimum distance between two points that can be resolved before their Airy disks overlap too much.


---

## How: The Workflow

The project uses a three-tier approach to validate the physics:
1.  **Analytical Derivation:** Mathematical proof using the Fresnel diffraction propagator (detailed in `em_lens_focusing.md`).
2.  **Symbolic Verification:** Using the **Wolfram Alpha MCP** to solve the complex Bessel integrals and find the exact "zeros" of the diffraction pattern.
3.  **Numerical Simulation:** An **Octave/MATLAB** script (`airy_lens.m`) that calculates the field intensity and visualizes the spot in 1D, 2D, and Logarithmic scales.

---

## Code Explanation (`airy_lens.m`)

The script is divided into functional blocks to transform the theory into a visual model.

### 1. Parameters & Constants
The script defines a standard optical setup:
* **$\lambda$ (500 nm):** Green light.
* **$f$ (50 mm):** The focal length of the lens.
* **$R$ (10 mm):** The radius of the lens aperture.
* **f-number ($N$):** Calculated as $f/D$. This value determines how "tightly" the lens can focus light.

### 2. Dimensionless Variable ($u$)
To simplify the Bessel calculation, we use a dimensionless radial coordinate:
$$u = \frac{2\pi R \rho}{\lambda f}$$
This maps the physical distance $\rho$ (microns) into a scale where the first dark ring always occurs at $u \approx 3.8317$.

### 3. Handling the Singularity
The Airy formula is $I(\rho) = I_0 [2J_1(u)/u]^2$. 
* **The Problem:** At the very center ($\rho=0$), $u=0$, which causes a "division by zero" error.
* **The Solution:** The code uses a logical mask (`idx = u > 1e-10`) and sets the center value to $1.0$ (since the limit of $2J_1(u)/u$ as $u \to 0$ is exactly 1).

### 4. Visualization
* **Figure 1 (Linear):** Shows the "Real" look of the intensity. It marks the **Rayleigh Radius** (the first zero).
* **Figure 2 (2D Map):** Uses `imagesc` to create a "False Color" image of what you would see on a camera sensor at the focal plane.
* **Figure 3 (Log Scale):** Uses `semilogy`. Because the outer rings are very dim (the first ring is only $\sim 1.7\%$ of the peak), they are hard to see on a linear scale. The log scale brings them into view.

---

## Usage

1.  **Analytical Review:** Read `em_lens_focusing.md` for the step-by-step math from the Fresnel integral to the Bessel solution.
2.  **Run Simulation:**
    ```bash
    octave airy_lens.m
    ```
3.  **Interpret Results:** The terminal will output the exact Rayleigh radius in microns. Compare this to the 1.22 approximation commonly used in photography and astronomy.

> **Note:** The script uses the `besselj` function, which is built into both MATLAB and GNU Octave. No additional toolboxes are required.


Below is a line-by-line breakdown of the `airy_lens.m` script in Markdown format, explaining the logic and the physics behind the implementation.

---

# Line-by-Line Code Explanation: `airy_lens.m`

This script simulates the diffraction-limited focal spot of a lens, known as the **Airy Pattern**.

## 1. Initialization and Parameters
```matlab
clear; clc;
```
* **`clear; clc;`**: Clears the workspace variables and the command window to ensure a fresh simulation environment.

```matlab
lambda = 500e-9;   % wavelength (500 nm, green light)
f      = 0.05;     % focal length (50 mm)
R      = 0.01;     % lens aperture radius (10 mm)
N      = f / (2*R); % f-number
```
* **`lambda`**: The wavelength of the incident monochromatic plane wave.
* **`f` & `R`**: Define the physical geometry of the lens.
* **`N`**: The f-number, a dimensionless ratio ($f/D$) that determines the "tightness" of the focus.

## 2. Coordinate Systems
```matlab
rho = linspace(0, 5e-6, 10000);   % 0 to 5 microns
```
* **`rho`**: Creates a vector of 10,000 points representing the radial distance from the center of the focal plane (from 0 to 5 µm).

```matlab
u = (2 * pi * R * rho) / (lambda * f);
```
* **`u`**: This is the dimensionless optical coordinate. The Airy pattern is mathematically defined as a function of $u$, which scales the physical distance $\rho$ based on the lens geometry and wavelength.

## 3. Calculating the Airy Intensity
```matlab
airy_val = ones(size(u));
idx = u > 1e-10;
airy_val(idx) = (2 * besselj(1, u(idx)) ./ u(idx)).^2;
```
* **`ones(size(u))`**: Initializes the intensity array with 1s.
* **`idx = u > 1e-10`**: A logical mask used to avoid "division by zero" at the center ($u=0$).
* **`besselj(1, ...)`**: Calculates the first-order Bessel function of the first kind ($J_1$).
* **The Formula**: Implements $I(\rho) = I_0 \left[\frac{2J_1(u)}{u}\right]^2$, which describes the focal spot intensity.

## 4. The Rayleigh Criterion
```matlab
u1 = 3.83170597020751;
rho_rayleigh = (u1 * lambda * f) / (2 * pi * R);
```
* **`u1`**: The first positive root of $J_1(u) = 0$.
* **`rho_rayleigh`**: Calculates the physical radius where the first dark ring occurs. This is the diffraction limit of the lens.

## 5. 1D Visualization (Linear Scale)
```matlab
figure(1);
plot(rho * 1e6, airy_val, 'b-', 'LineWidth', 2);
hold on;
plot([rho_rayleigh rho_rayleigh]*1e6, [0 1], 'r--', 'LineWidth', 1.5);
```
* **`rho * 1e6`**: Scales the x-axis to micrometers (µm) for readability.
* **The Plot**: Displays the central "Airy disk" and the secondary rings.
* **Red Dashed Line**: Marks the exact position of the Rayleigh radius.

## 6. 2D Focal Spot Generation
```matlab
sz = 500;
ax = linspace(-5e-6, 5e-6, sz);
[X, Y] = meshgrid(ax, ax);
RHO2D = sqrt(X.^2 + Y.^2);
```
* **`meshgrid`**: Creates a 2D grid of $(x,y)$ coordinates to simulate a camera sensor.
* **`RHO2D`**: Calculates the radial distance for every pixel in the 2D grid.

```matlab
U2D   = (2 * pi * R * RHO2D) / (lambda * f);
I2D   = ones(sz, sz);
mask  = U2D > 1e-10;
I2D(mask) = (2 * besselj(1, U2D(mask)) ./ U2D(mask)).^2;
```
* These lines repeat the Airy calculation for the entire 2D array.

```matlab
imagesc(ax*1e6, ax*1e6, I2D);
colormap(hot);
```
* **`imagesc`**: Displays the 2D intensity as a false-color image.
* **`colormap(hot)`**: Uses a "heat" color scale (black to red to yellow) to mimic light intensity.

## 7. 1D Visualization (Log Scale)
```matlab
figure(3);
semilogy(rho * 1e6, max(airy_val, 1e-6), 'b-', 'LineWidth', 2);
```
* **`semilogy`**: Plots the y-axis on a logarithmic scale.
* **Why?**: The secondary rings are much dimmer than the central spot. A log scale makes these diffraction rings clearly visible.

## 8. Output and Window Management
```matlab
fprintf('Rayleigh radius  : %.4f µm\n', rho_rayleigh*1e6);
waitfor(figure(1));
```
* **`fprintf`**: Prints the numerical results to the console for verification.
* **`waitfor`**: Keeps the script active and the plots open until the user manually closes the window.

To transition the current script from a static verification tool into a design and exploration tool, you can modify the parameters to observe how physical changes affect the focal spot.

Below are three ways to alter the code to explore different optical phenomena:

---

## 1. Parameter Sweeping (The "What If" Analysis)
Instead of a single value for the focal length ($f$) or aperture ($R$), you can use a `for` loop to overlay multiple plots. This helps you visualize how the **f-number** affects the resolution.

**What to change:**
* Wrap the 1D plotting code in a loop.
* Vary the aperture radius $R$ (e.g., $5\text{ mm}, 10\text{ mm}, 20\text{ mm}$).

**Code snippet to add:**
```matlab
radii = [0.005, 0.01, 0.02]; % 5mm, 10mm, 20mm
figure(4); hold on;
for R_test = radii
    u_test = (2 * pi * R_test * rho) / (lambda * f);
    I_test = (2 * besselj(1, u_test) ./ u_test).^2;
    plot(rho * 1e6, I_test, 'DisplayName', sprintf('R = %.0f mm', R_test*1e3));
end
xlabel('Distance (\mu m)'); ylabel('Intensity');
legend; title('Resolution vs. Aperture Size');
```


---

## 2. Simulating Different Light Sources
You can explore how the color of light changes the "blur" of the focus. Shorter wavelengths (blue/UV) result in tighter spots than longer wavelengths (red/IR).

* **To explore this:** Change `lambda` to `400e-9` (Violet) or `700e-9` (Red).
* **Observation:** You will notice that the Rayleigh radius ($\rho = 1.22 \lambda N$) shrinks as the wavelength decreases, which is why Blu-ray players can store more data than DVDs.

---

## 3. Changing the Aperture Shape (Advanced)
The current code assumes a circular aperture, which leads to the Bessel function ($J_1$) solution. If you change the lens to a **square aperture**, the pattern changes to a 2D Sinc function.

**How to alter the 2D code:**
1.  In `figure(2)`, instead of calculating `RHO2D` (the radius), calculate $X$ and $Y$ independently.
2.  Replace the Bessel formula with the Sinc formula: $I(x,y) \propto \text{sinc}^2(ax) \cdot \text{sinc}^2(ay)$.



---

## 4. Comparing Gaussian Beams vs. Plane Waves
The current script assumes a **Plane Wave** (uniform light across the whole lens). In reality, many lasers are **Gaussian Beams**.

**To explore this:**
* Multiply the aperture field by a Gaussian weighting: $U = U_0 \exp(-r^2/w^2)$.
* **Observation:** You will see the "rings" of the Airy pattern disappear, leaving a smooth Gaussian spot.

### Summary of Design Path Upgrades
| Goal | Action in Code |
| :--- | :--- |
| **Increase Resolution** | Increase $R$ or Decrease $\lambda$ |
| **Observe "Ringing"** | View Figure 3 (Log Scale) |
| **Optimize Focal Depth** | Create a 3D plot varying $z$ around the focal plane $f$ |

By adjusting these variables, you move from simply calculating a result to performing **Optical System Design**.

To evolve this project from a basic diffraction model into a professional optical design or research tool, here are five strategic next steps:

---

## 1. Longitudinal Intensity Mapping (The "Focal Volume")
Currently, the code only calculates the intensity at the exact focal plane ($z = f$). In real-world research, you need to know how the beam behaves as it approaches and leaves the focus.
* **The Research:** Modify the Fresnel propagator to calculate the field at various distances $z$ near the focus.
* **The Goal:** Visualize the "hourglass" shape of the light beam and determine the **Depth of Focus**.


## 2. Implement Wavefront Aberrations
Perfect lenses (diffraction-limited) are rare. Real lenses have "imperfections" like spherical aberration, coma, or astigmatism.
* **The Research:** Introduce a phase error term $W(x,y)$ into the lens transform: $t(x,y) = \exp(-ik[\frac{x^2+y^2}{2f} + W(x,y)])$.
* **The Goal:** Observe how the symmetric Airy disk deforms and loses peak intensity (Strehl ratio) due to lens defects.

## 3. High-NA (Numerical Aperture) Modeling
The paraxial approximation used in the current code (Fresnel) breaks down for "fast" lenses (e.g., $f/1.0$ or microscope objectives).
* **The Research:** Transition from Fresnel diffraction to the **Debye-Wolf vector diffraction theory**.
* **The Goal:** Account for the polarization of light, which becomes critical when the light is focused at very steep angles.


## 4. Multi-Wavelength (Polychromatic) Analysis
Laser light is monochromatic, but most imaging systems use white light or broadband sources.
* **The Research:** Create a loop that calculates Airy patterns for a spectrum of wavelengths (e.g., 400nm to 700nm) and sums their intensities.
* **The Goal:** Simulate **chromatic aberration** and see how different colors focus at different positions, blurring the final image.

## 5. Computational Optimization with Meep (FDTD)
The current Octave script is an analytical approximation. To research novel structures like **Metalenses** or nanophotonics, you need a full-wave Maxwell solver.
* **The Research:** Export your lens geometry to a tool like **Meep** (Finite-Difference Time-Domain).
* **The Goal:** Model how light interacts with structures smaller than the wavelength, where the "thin lens" approximation no longer applies.

---

### Comparison of Methods
| Method | Complexity | Best For |
| :--- | :--- | :--- |
| **Current (Scalar)** | Low | Basic understanding of diffraction limits. |
| **Aberration Modeling** | Medium | Designing real-world camera or telescope lenses. |
| **Vectorial Theory** | High | High-power laser focusing and microscopy. |
| **FDTD (Meep)** | Very High | Nanotechnology and sub-wavelength photonics. |

Would you like to try implementing the code for Step 1 to see how the beam "waist" forms?

