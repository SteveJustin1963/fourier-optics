% EM Wave Focusing Through a Thin Lens - Airy Pattern
% Plots the diffraction-limited focal spot intensity (Airy pattern)
% I(rho) = I0 * [2*J1(u)/u]^2,  u = 2*pi*R*rho / (lambda*f)

clear; clc;

%% Parameters
lambda = 500e-9;   % wavelength (500 nm, green light)
f      = 0.05;     % focal length (50 mm)
R      = 0.01;     % lens aperture radius (10 mm)
N      = f / (2*R); % f-number

%% Radial coordinate at focal plane
rho = linspace(0, 5e-6, 10000);   % 0 to 5 microns

%% Dimensionless variable u
u = (2 * pi * R * rho) / (lambda * f);

%% Airy pattern intensity  [handle u=0 limit: 2*J1(u)/u -> 1 as u->0]
airy_val = ones(size(u));
idx = u > 1e-10;
airy_val(idx) = (2 * besselj(1, u(idx)) ./ u(idx)).^2;

%% Rayleigh radius (first zero of J1 at u = 3.8317)
u1 = 3.83170597020751;
rho_rayleigh = (u1 * lambda * f) / (2 * pi * R);

%% ── Plot 1: Airy pattern (linear scale) ─────────────────────────────────
figure(1);
plot(rho * 1e6, airy_val, 'b-', 'LineWidth', 2);
hold on;
plot([rho_rayleigh rho_rayleigh]*1e6, [0 1], 'r--', 'LineWidth', 1.5);
text(rho_rayleigh*1e6 + 0.05, 0.05, sprintf('Rayleigh = %.3f µm', rho_rayleigh*1e6), 'Color', 'r');
hold off;
xlabel('Radial distance \rho  (µm)');
ylabel('Normalised intensity  I/I_0');
title(sprintf('Airy Pattern — f/%.0f lens, \\lambda = %d nm', N, lambda*1e9));
grid on;
legend('I(\rho) = [2J_1(u)/u]^2', 'Rayleigh radius', 'Location', 'northeast');

%% ── Plot 2: 2D false-colour focal spot ──────────────────────────────────
figure(2);
sz = 500;
ax = linspace(-5e-6, 5e-6, sz);
[X, Y] = meshgrid(ax, ax);
RHO2D = sqrt(X.^2 + Y.^2);
U2D   = (2 * pi * R * RHO2D) / (lambda * f);
I2D   = ones(sz, sz);
mask  = U2D > 1e-10;
I2D(mask) = (2 * besselj(1, U2D(mask)) ./ U2D(mask)).^2;

imagesc(ax*1e6, ax*1e6, I2D);
axis image;
colormap(hot);
colorbar;
xlabel('x  (µm)');
ylabel('y  (µm)');
title('2D Focal Spot (Airy Disk)');

%% ── Plot 3: Log scale — shows outer rings clearly ───────────────────────
figure(3);
semilogy(rho * 1e6, max(airy_val, 1e-6), 'b-', 'LineWidth', 2);
hold on;
plot([rho_rayleigh rho_rayleigh]*1e6, [1e-5 1], 'r--', 'LineWidth', 1.5);
hold off;
xlabel('Radial distance \rho  (µm)');
ylabel('Normalised intensity  (log scale)');
title('Airy Pattern — Log Scale (outer rings visible)');
grid on;
ylim([1e-5 1]);

%% ── Print key values ─────────────────────────────────────────────────────
fprintf('\n=== Results ===\n');
fprintf('Wavelength       : %d nm\n',        lambda*1e9);
fprintf('Focal length     : %.0f mm\n',      f*1e3);
fprintf('Aperture radius  : %.0f mm\n',      R*1e3);
fprintf('f-number (N)     : f/%.1f\n',       N);
fprintf('Rayleigh radius  : %.4f µm\n',      rho_rayleigh*1e6);
fprintf('  = 1.22 * lambda * N = %.4f µm\n', 1.22*lambda*N*1e6);
fprintf('First zero u1    : %.10f\n',        u1);

%% Keep all windows open until user closes them
disp('Plots open — close windows or press Ctrl+C to exit.');
waitfor(figure(1));
