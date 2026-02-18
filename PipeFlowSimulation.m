clc;
clear;
close all;

% inputs
nx = input('Enter pipe length grid size (m): ');
ny = input('Enter pipe height grid size (m): ');
inletPressure = input('Enter inlet pressure value: ');
outletPressure = input('Enter outlet pressure value: ');
maxIter = input('Enter maximum iterations: ');
tolerance = input('Enter convergence tolerance: ');

% start
phi = zeros(nx, ny);
phi_old = phi;

% conditions
phi(:,1) = inletPressure;
phi(:,end) = outletPressure;
phi(1,:) = 0;
phi(end,:) = 0;

% solving
error_history = zeros(maxIter,1);

figure;

for k = 1:maxIter
    
    phi_old = phi;
    
    for i = 2:nx-1
        for j = 2:ny-1
            phi(i,j) = 0.25 * ( ...
                phi(i+1,j) + ...
                phi(i-1,j) + ...
                phi(i,j+1) + ...
                phi(i,j-1));
        end
    end
    
    % convergence error
    error = max(max(abs(phi - phi_old)));
    error_history(k) = error;
    
    % Live animation
    if mod(k,50) == 0
        surf(phi)
        shading interp
        colorbar
        c = colorbar;                 
        c.Label.String = 'Pressure (Pa)';  
        title(['Pressure Field - Iteration ', num2str(k)])
        xlabel('Pipe Length (m)')
        ylabel('Pipe Height (m)')
        zlabel('Pressure (Pa)')
        drawnow
    end
    
    if error < tolerance
        disp(['Converged at iteration ', num2str(k)])
        break
    end
end

% plot
figure;
surf(phi)
shading interp
colorbar
title('Final Pressure Distribution')
xlabel('Pipe Length')
ylabel('Pipe Height')
zlabel('Pressure')
rotate3d on

% Velocity = negative gradient of pressure
[dpdx, dpdy] = gradient(phi);

u = -dpdx;
v = -dpdy;

figure;
quiver(u, v)
title('Velocity Field (Vector Plot)')
xlabel('Pipe Length')
ylabel('Pipe Height')

% plot
figure;
semilogy(error_history(1:k))
title('Solver Convergence History')
xlabel('Iteration')
ylabel('Error (log scale)')
grid on
