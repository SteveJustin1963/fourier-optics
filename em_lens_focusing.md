claude --dangerously-skip-permissions  --resume 2d35f4ad-cbb9-4307-aa2d-a6b20fe736af




# EM Wave Focusing Through a Thin Lens

## Wolfram Alpha MCP Setup

To get Wolfram Alpha working in Claude Code:

1. Go to https://developer.wolframalpha.com/access — sign up / log in
2. Create a new app, select **Full Results API**, copy the App ID
3. Add the MCP server to Claude Code (user scope so it works in every session):

```bash
claude mcp remove wolfram-alpha  # remove any old/broken entry first
claude mcp add wolfram-alpha --scope user -e WOLFRAM_APP_ID=YOUR_APP_ID -- npx -y wolfram-mcp
```

4. Restart Claude Code — run `claude mcp list` to confirm `wolfram-alpha: ✓ Connected`

> App ID used in this setup: `YWTXVYT597`  
> Correct npm package: `wolfram-mcp` (not `wolfram-alpha-mcp` — that package does not exist)

---

## Problem

Monochromatic plane wave $U_\text{in} = U_0 e^{ikz}$, wavelength $\lambda$, wavenumber $k = 2\pi/\lambda$, incident on a thin lens of focal length $f$ and aperture radius $R$. Find the field at the focal plane and derive the resolution limit.

---

## Step 1 — Thin Lens Phase Transform

The lens imposes a quadratic phase delay (paraxial approximation):

$$t(x,y) = \exp\!\left(-\frac{ik}{2f}(x^2+y^2)\right)$$

Field immediately after the lens:

$$U(x,y,0^+) = U_0\, t(x,y) = U_0\exp\!\left(-\frac{ik}{2f}(x^2+y^2)\right)$$

---

## Step 2 — Fresnel Diffraction Propagator

The Huygens–Fresnel paraxial propagator to distance $d$:

$$U(x',y',d) = \frac{e^{ikd}}{i\lambda d} \iint U(x,y,0^+)\, \exp\!\left(\frac{ik}{2d}\left[(x'-x)^2+(y'-y)^2\right]\right) dx\, dy$$

Expand the Fresnel phase:

$$\exp\!\left(\frac{ik}{2d}\left[(x'-x)^2+(y'-y)^2\right]\right) = \exp\!\left(\frac{ik}{2d}(x'^2+y'^2)\right) \cdot \exp\!\left(\frac{ik}{2d}(x^2+y^2)\right) \cdot \exp\!\left(-\frac{ik}{d}(x'x+y'y)\right)$$

Combine with the lens phase at $d = f$:

$$\underbrace{-\frac{ik}{2f}(x^2+y^2)}_{\text{lens}} + \underbrace{\frac{ik}{2f}(x^2+y^2)}_{\text{Fresnel}} = 0$$

**The quadratic phase terms cancel exactly.** This is the defining property of a lens — it performs an exact Fourier transform at its focal plane.

---

## Step 3 — Field at the Focal Plane

$$\boxed{U(x',y',f) = \frac{U_0\, e^{ikf}}{i\lambda f}\,\exp\!\left(\frac{ik}{2f}(x'^2+y'^2)\right) \iint_{\text{aperture}} \exp\!\left(-\frac{ik}{f}(x'x+y'y)\right) dx\, dy}$$

This is a **2D Fourier transform** of the aperture function, evaluated at spatial frequencies:

$$\xi = \frac{x'}{\lambda f}, \qquad \eta = \frac{y'}{\lambda f}$$

---

## Step 4 — Evaluate the Aperture Integral

Switch to polar coordinates: $x = r\cos\theta$, $y = r\sin\theta$, $x' = \rho\cos\phi$, $y' = \rho\sin\phi$.

The double integral becomes:

$$I = \int_0^R \int_0^{2\pi} \exp\!\left(-\frac{ik\rho r}{f}\cos(\theta-\phi)\right) r\, d\theta\, dr$$

The angular integral gives a Bessel function of the first kind:

$$\int_0^{2\pi} e^{-i\alpha\cos\theta}\,d\theta = 2\pi J_0(\alpha)$$

So:

$$I = 2\pi \int_0^R J_0\!\left(\frac{k\rho r}{f}\right) r\, dr$$

### Wolfram Alpha query

```
integrate r * BesselJ[0, a*r] dr from 0 to R
```

**Live Wolfram result (confirmed):**

$$\int_0^R r\,J_0(ar)\,dr = \frac{R\,J_1(aR)}{a}$$

With $a = k\rho/f$:

$$I = 2\pi \cdot \frac{Rf}{k\rho}\,J_1\!\left(\frac{kR\rho}{f}\right) = \pi R^2 \cdot \frac{2J_1(u)}{u}$$

where:

$$u = \frac{kR\rho}{f} = \frac{2\pi R\rho}{\lambda f}$$

---

## Step 5 — Intensity: The Airy Pattern

Substituting back:

$$\boxed{I(\rho) = I_0 \left[\frac{2J_1(u)}{u}\right]^2, \qquad u = \frac{2\pi R\rho}{\lambda f}}$$

This is the **Airy pattern** — the diffraction-limited point spread function of a circular aperture.

### Wolfram Alpha queries

```
Plot (2*BesselJ[1,u]/u)^2 for u from 0.001 to 15
```

**Live Wolfram plot:**

![Airy pattern](https://public6.wolframalpha.com/files/GIF_c2kggvktl.gif)

```
BesselJZero[1, 1] numerical value
```

**Live Wolfram result:** $u_1 = 3.83170597020751231\ldots$ (to 60+ decimal places, mode: `llm`)

---

## Step 6 — Rayleigh Resolution Criterion

The first dark ring occurs at $J_1(u_1) = 0$, i.e. $u_1 = 3.83170597...$ (exact from Wolfram):

$$\rho_\text{Rayleigh} = \frac{u_1 \lambda f}{2\pi R} = \frac{3.8317\,\lambda f}{2\pi R} \approx 0.61\,\frac{\lambda f}{R} = 1.22\,\frac{\lambda f}{D}$$

where $D = 2R$ is the lens diameter. Writing $f/D \equiv N$ (the f-number):

$$\boxed{\rho_\text{Rayleigh} = 1.22\,\lambda N}$$

---

## Summary

| Step | Physics | Key result |
|---|---|---|
| Lens phase $t(x,y)$ | Converts plane wave into converging spherical wave | $\exp(-ik(x^2+y^2)/2f)$ |
| Fresnel propagation to $z=f$ | Quadratic phases cancel — becomes a pure Fourier transform | Phase cancellation |
| Circular aperture FT | Bessel function via $\int J_0$ identity | $\pi R^2 \cdot 2J_1(u)/u$ |
| Focal spot | Airy disk intensity pattern | $I \propto [2J_1(u)/u]^2$ |
| Resolution limit | Rayleigh criterion from first zero of $J_1$ | $\rho = 1.22\lambda N$ |

---

## Octave Code

`airy_lens.m` — plots the Airy pattern numerically and confirms the Wolfram results.

Run with:

```bash
octave airy_lens.m
```

Produces 3 figures (all stay open until you close Figure 1):

| Figure | Content |
|---|---|
| 1 | Airy pattern linear scale with Rayleigh radius marked |
| 2 | 2D false-colour focal spot (Airy disk) |
| 3 | Log scale — outer diffraction rings visible |

**Octave output (f/2.5 lens, $\lambda = 500$ nm):**

```
Wavelength       : 500 nm
Focal length     : 50 mm
Aperture radius  : 10 mm
f-number (N)     : f/2.5
Rayleigh radius  : 1.5246 µm   (exact Bessel zero)
  = 1.22 * lambda * N = 1.5250 µm  (rounded formula)
First zero u1    : 3.8317059702
```

The tiny difference (1.5246 vs 1.5250 µm) is because $1.22$ is the rounded form of $j_{1,1}/\pi = 3.8317.../\pi$. Both are correct.

---

## Wolfram MCP Modes

| Mode | API used | Best for |
|---|---|---|
| `llm` (default) | `/v2/query` | Symbolic maths, Bessel functions, general science |
| `full` | `/v2/query` | Plots, step-by-step working, structured data |
| `short` | `/v1/result` | Simple factual/arithmetic only — fails on special functions (501 error) |

---

## Research & Design Path

### What this workflow is

```
Derive analytically → Prove symbolically (Wolfram) → Simulate numerically (Octave)
```

This is the **classical research path** — best when the governing equations are known, geometry is clean, and paraxial/linear approximations hold.

### What it's missing for designing new things

| Gap | What fills it |
|---|---|
| No parameter exploration | Octave sweeps over $f$, $R$, $\lambda$ — plot families of curves |
| No optimisation | Define a cost function (e.g. smallest spot), then optimise |
| Paraxial breaks down | Full-wave EM sim — **Meep** (FDTD), COMSOL for real geometry |
| Real optical design | **Zemax/OpticStudio** — industry standard for actual lens design |
| Experimental validation | Eventually theory must meet measurement |

### A stronger path for novel design

```
Physical intuition
      ↓
Analytical model (approximate, fast)
      ↓
Wolfram — verify key integrals/identities
      ↓
Numerical simulation — explore parameter space
      ↓
Optimisation — find best design for your goal
      ↓
Full-wave / high-fidelity sim — remove approximations
      ↓
Experiment / fabrication
```

The biggest upgrade from the current workflow would be **parameter sweeps in Octave** — varying $f$, $R$, $\lambda$ and plotting how the Airy disk changes. That turns the simulation from a verification tool into a design tool.

---

## Notes

- The Fresnel approximation holds when $z \gg (x^2+y^2)_\text{max}/\lambda$ (paraxial regime)
- The thin lens model assumes the lens thickness is negligible compared to $f$
- For a Gaussian beam instead of a plane wave, the focal spot is a Gaussian (no Airy rings) — the aperture integral becomes $\int_0^\infty$ and evaluates without Bessel functions
- The phase factor $\exp(ik(x'^2+y'^2)/2f)$ in front of the Fourier transform is unity on-axis and is often dropped when only the intensity $|U|^2$ is needed
