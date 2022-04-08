%% Load
clear
load('lower_upper_bound_soft_robot_128_128_zeta_o.2.mat')
load('../soft_robot_w_b_128_128.mat')
load('../Matlab_data/Mesh_points.mat')
load('../Matlab_data/obstacles_1_100_50000.mat')
load('../Matlab_data/Performances_all.mat');
load('../Matlab_data/Designs_all.mat')
designs = double(Designs_all);
state_params = double(Performances_all);
% sample_num = 1:100:50000;



%% Test vals
% for i=1:10
%     w_numpy{i}(abs(w_numpy{i})<1e-5)=0;
% end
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

design_all = [];
time_all= [];
%calculate the results for 50 random samples
rng(5)
rendom_samples = randperm(50000,1000);
% delete(gcp('nocreate'))
% parpool(128)
vertex_center = 2:3:63;
vertex_all = 2:63;
vertex_edge = setdiff(vertex_all,vertex_center);
for i = 1:1000
    i
  target = state_params(rendom_samples(i),:);
  target = target(:,123:124);
  obstacles_ = double(obstacles(rendom_samples(i),:));
  [design, time] = main_loop(target, l_h, u_h, w_b_net, obstacles_, Mesh_points,vertex_edge);
  design_all = [design_all ;design]; 
  time_all = [time_all, time];
  time
  save('softrobot_withObstacle_zeta_0.2.mat','time_all','design_all')

end
%%
function [design, time] = main_loop(target, l_h, u_h, w_b_net, obstacles_, Mesh_points,vertex_edge)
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
    target = target;
    input_size = size(target,1);
    % Ink selection binary variables
    % x_b = binvar(1,lay_neuron_size(1));
    %coreset size
    input_size = size(target,1);
    Z = sdpvar(input_size,size(target,2));
    % Define the variables and set the always active and always deactive relus.
    x{1} = sdpvar(input_size,lay_neuron_size(1));
        vector1 = x{1}(:, 1:20);
    vector2 = x{1}(:, 21:end);

    for lay =2:depth_ind
        x{lay} = sdpvar(input_size,lay_neuron_size(lay),'full');
        z{lay-1} = binvar(input_size,lay_neuron_size(lay),'full');
        out{lay-1} = x{lay-1} * w{lay-1} + repmat(b{lay-1},[input_size 1]);

    end

    % last layer does not have relu!
    y = x{end} * w{end} + repmat(b{end},[input_size 1]);
    target_reproduced = y(:,123:124);
    % Define the piecewise linear Relu constraints.
    constraints = [];
    for layer =1:depth_ind-1
        constraints = [constraints,
            x{layer+1} >= out{layer},...
            x{layer+1} >= 0, ...
            x{layer+1} <= repmat(u_h{layer+1},[input_size 1]).*z{layer}, ...
            x{layer+1} <= out{layer}-repmat(l_h{layer+1},[input_size 1]).*(1-z{layer}), ...
            ];
    end
    % define obstacle loss

    Meshpoints = double(Mesh_points);
    finalpose = y + Meshpoints;
    obstacles_ = repmat(obstacles_,1,103);
    finalpose_obstecle_dist = abs(finalpose - obstacles_);
    finalpose_obstecle_dist = finalpose_obstecle_dist(1:2:end) + finalpose_obstecle_dist(2:2:end);
    
    r=0.9;
    % Define the selection constraints.
    % constraints = [constraints, 0 <= x{1} , x{1} <= repmat(x_b,[input_size 1]), sum(x_b)<=2, Z >= (y-target), Z >= -(y-target)];
    constraints = [constraints, -0.2 <= x{1} , x{1} <= 0.2, Z >= (target_reproduced-target), Z >= -(target_reproduced-target)];
    constraints = [constraints, -0.2<=(vector1(:,2:end-1)-(vector1(:,3:end) + vector1(:,1:end-2))), (vector1(:,2:end-1)-(vector1(:,3:end) + vector1(:,1:end-2)))<=0.2];
    constraints = [constraints, -0.2<=(vector2(:,2:end-1)-(vector2(:,3:end) + vector2(:,1:end-2))), (vector2(:,2:end-1)-(vector2(:,3:end) + vector2(:,1:end-2)))<=0.2];
    constraints = [constraints, finalpose_obstecle_dist(vertex_edge(10:30)) >=r*sqrt(2)];
    % Define the objective
    objective =   sum(sum(Z));

    options = sdpsettings('solver','gurobi', 'gurobi.Threads', 0,  'gurobi.MIPFocus', 0, 'gurobi.TimeLimit', 1000);
    sol = optimize(constraints, objective, options);
    time = sol.solvertime;
    design = double(x{1});
    
end