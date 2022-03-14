% This file does the work. It will genreate all the data files given the bounds of the particle, the number of examples to generate, and the number of layers in the particle. It will save the data into the data/ folder.
%
addpath 'spherical_T_matrix';
addpath 'spherical_T_matrix/bessel';

values = [];
myspects = [];

low_bound = 0; %30;
core_low_bound = 30;
up_bound = 70;
num_iteration = 100;
n = 0;

num_layers = 4;

% parpool(128)
for n=1:num_iteration
    [spect, r] = main_loop(num_layers, up_bound,core_low_bound, low_bound);
    myspects = [myspects spect(1:2:401,1)]; % Use 200 points in the spectrum.
    values = [values ; r];
    if rem(n, 1000) ==0
        disp('On: ')
        disp(n)
        disp(num_iteration)
    end
end

save('spects_Si_Tio2_Au_Ag_H2O_test.mat','myspects');
save('values_Si_Tio2_Au_Ag_H2O_test.mat','values');

function [spect, r]=main_loop(num_layers, up_bound,core_low_bound, low_bound)
    r = [];
    for i = 1:num_layers
        if i == 1
            r1 = round(rand*(up_bound-core_low_bound)+core_low_bound,1);
            r = [r r1];
        else
            r1 = round(rand*(up_bound-low_bound)+low_bound,1);
            r = [r r1];
        end
    end
    spect = scatter_sim_0_gen_single_spect_specific_layers_ds10_v1(r);


end