%% Load
clear
% load('Z:\Neural Computational Design\Paper Material\NN Painting  Ink Selection\Kmeans_coreset_200_approx_spec.mat')
load('gray_spec_gt.mat')
load('lower_upper_bound_Ink_50_50.mat')
% load('../44ink_net_50_50_w_b.mat')
load('44ink_net_50_50_w_b.mat')

% load('Z:\Neural Computational Design\Paper Material\Relu_color ramp\Epson Relu\numpy_w_b.mat')
% load('Z:\Neural Computational Design\Paper Material\Relu_color ramp\Canon\yellow_cyan_spec.mat')


%% Test vals

l_h = lower_bound_all;
u_h = upper_bound_all;
% for i=1:4
%   l_h{i} = lower_bound{i}-1e-16;
%   u_h{i} = upper_bound{i}+1e-16;
% end

%Load the weights and biases of the neural net.
w_b_net = w_numpy;
% Calculate the tight bounds for big M problrm, if available load them
% instead.

net_ind = size(w_b_net,2);
depth_ind = net_ind/2;

lay_neuron_size(1) = size(double(w_b_net{1})',1);
for lay =1:depth_ind
    w{lay} = double(w_b_net{2*lay-1})';
    
    b{lay} = double(w_b_net{2*lay});
    
    lay_neuron_size(lay+1) = size(w{lay},2);
end


%% Initializing the variables
%Load the target spectra to be reproduced.

% spec_test = double(gray_spec(i,:));

MILP_map_all = [];
time_all= [];
area_coverage_all = [];
% parpool(128)
n_samples = 1:1:size(gray_spec,1);
parfor i=1:size(n_samples,2)
    i
  spec_test = double(gray_spec(n_samples(i),:));
  MILP_map = [];
  time = [];
  area_coverage = [];
  [MILP_map, time, area_coverage] = main_loop(spec_test, l_h, u_h, w_b_net);
  MILP_map_all = [MILP_map_all ;MILP_map]; 
  time_all = [time_all, time];
  area_coverage_all = [area_coverage_all; area_coverage];
  
end
save('MILP_gray_ramp_50_50.mat','time_all','MILP_map_all', 'area_coverage_all')
%%
function [graysample, time, area_coverage] = main_loop(spec_test, l_h, u_h, w_b_net)
    % Calculate the tight bounds for big M problrm, if available load them
    % instead.

    net_ind = size(w_b_net,2);
    depth_ind = net_ind/2;

    lay_neuron_size(1) = size(double(w_b_net{1})',1);
    for lay =1:depth_ind
        w{lay} = double(w_b_net{2*lay-1})';

        b{lay} = double(w_b_net{2*lay});

        lay_neuron_size(lay+1) = size(w{lay},2);
    end
  
    constraints =[];
    target = spec_test;
    input_size = size(target,1);
    % Ink selection binary variables
    % x_b = binvar(1,lay_neuron_size(1));
    %coreset size
    input_size = size(target,1);
    Z = sdpvar(input_size,31);
    % Define the variables and set the always active and always deactive relus.
    x{1} = sdpvar(input_size,lay_neuron_size(1));

    for lay =2:depth_ind
        x{lay} = sdpvar(input_size,lay_neuron_size(lay),'full');
        z{lay-1} = binvar(input_size,lay_neuron_size(lay),'full');
        out{lay-1} = x{lay-1} * w{lay-1} + repmat(b{lay-1},[input_size 1]);
        %Fix stable ReLUs

    end

    % last layer does not have relu!
    y = x{end} * w{end} + repmat(b{end},[input_size 1]);
    % Define the piecewise linear Relu constraints.

    for layer =1:depth_ind-1
        constraints = [constraints,
            x{layer+1} >= out{layer},...
            x{layer+1} >= 0, ...
            x{layer+1} <= repmat(u_h{layer+1},[input_size 1]).*z{layer}, ...
            x{layer+1} <= out{layer}-repmat(l_h{layer+1},[input_size 1]).*(1-z{layer}), ...
            ];
    end

    % Define the selection constraints.
    % constraints = [constraints, 0 <= x{1} , x{1} <= repmat(x_b,[input_size 1]), sum(x_b)<=2, Z >= (y-target), Z >= -(y-target)];
    constraints = [constraints ,0 <= x{1} , x{1} <= 1, Z >= (y-target), Z >= -(y-target)];

    % Define the objective
    objective =   sum(sum(Z));

    options = sdpsettings('solver','gurobi', 'gurobi.Threads', 0,  'gurobi.MIPFocus', 0);
    tic
    sol = optimize(constraints, objective, options);
    time = toc;
    graysample = double(y);
    area_coverage = double(x{1});
    
end