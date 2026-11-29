function simulated = generate_simulated_data(at_sensors, sensors)
% GENERATE_SIMULATED_DATA  Create SYNTHETIC "measurements" by adding noise.
%
%   simulated = generate_simulated_data(at_sensors, sensors)
%
%   THESE ARE NOT REAL EXPERIMENTAL DATA. They are the analytical
%   predictions plus computer-generated random noise, used only to practise
%   comparing predictions with measurements.
%
%   Noise model:
%     measured = analytical + noise
%     noise ~ Normal(mean = 0, standard deviation = sigma_noise)
%     sigma_noise = (noise_percent / 100) * (largest |analytical value| at the sensors)
%
%   The noise is scaled to the largest reading (like a "% of full scale"
%   sensor accuracy) rather than to each individual reading. This is
%   because the true strain at the free end is exactly zero, and 2% of
%   zero would give a perfect, noise-free reading there.
%
%   Inputs:
%     at_sensors - analytical results at the sensor locations
%                  (from cantilever_analysis), uses .deflection, .strain_top
%     sensors    - struct with fields x, noise_percent, seed
%
%   Outputs (struct):
%     simulated.x                    - sensor locations [m]
%     simulated.deflection           - simulated deflection [m]
%     simulated.strain_top           - simulated top-fiber strain [m/m]
%     simulated.deflection_noise_std - noise std. dev. used [m]
%     simulated.strain_noise_std     - noise std. dev. used [m/m]
%
%   Educational practice project - not validated for engineering design.

    % Fixed seed so the "random" numbers are the same on every run
    rng(sensors.seed);

    fraction = sensors.noise_percent / 100;

    deflection_noise_std = fraction * max(abs(at_sensors.deflection));
    strain_noise_std     = fraction * max(abs(at_sensors.strain_top));

    deflection_noise = deflection_noise_std * randn(size(at_sensors.deflection));
    strain_noise     = strain_noise_std     * randn(size(at_sensors.strain_top));

    simulated.x                    = sensors.x;
    simulated.deflection           = at_sensors.deflection + deflection_noise;
    simulated.strain_top           = at_sensors.strain_top + strain_noise;
    simulated.deflection_noise_std = deflection_noise_std;
    simulated.strain_noise_std     = strain_noise_std;
end
