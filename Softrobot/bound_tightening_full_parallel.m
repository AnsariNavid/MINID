%% Load
clear
load('../soft_robot_w_b_128_128.mat')
% load('Z:\Inversion with uncertainty\SoftRobot\soft_robot_w_b.mat')

%% Test vals
% for i=1:10
%     w_numpy{i}(abs(w_numpy{i})<1e-5)=0;
% end
% delete(gcp('nocreate'))
% parpool(128)

tic
for n_layer= 2:size(w_numpy,2)/2
    %
    n_layer
    
    %Load the weights and biases of the neural net.
    w_b_net = w_numpy(1:2*(n_layer));
    % Calculate the tight bounds for big M problrm, if available load them
    % instead.
    % [u_h, l_h] = l_u_calc(w_b_net);
    net_ind = size(w_b_net,2);
    depth_ind = net_ind/2;
    
    
    lower_bound_all{1} = -0.2;
    upper_bound_all{1} = 0.2;
    
    lower_bound = zeros(1,size(w_numpy{2*n_layer-1},2));
    upper_bound = zeros(1,size(w_numpy{2*n_layer-1},2)); 
    parfor n_neuron = 1:size(w_numpy{2*n_layer-1},2)
        n_neuron
        [lower_bound(n_neuron), upper_bound(n_neuron)] = loop_main(n_neuron, lower_bound_all, upper_bound_all, depth_ind, w_b_net);

    end
    
    lower_bound_all{n_layer} = lower_bound;
    upper_bound_all{n_layer} = upper_bound;
    
    
end
time = toc;
save('lower_upper_bound_soft_robot_128_128_zeta_o.2.mat','lower_bound_all','upper_bound_all','time')

 
 
 
 
 
 function [lower_bound, upper_bound] = loop_main(n_neuron, lower_bound_all, upper_bound_all, depth_ind, w_b_net)
        
        lay_neuron_size(1) = size(double(w_b_net{1})',1);
        for lay =1:depth_ind
            w{lay} = double(w_b_net{2*lay-1})';
            b{lay} = double(w_b_net{2*lay});
            lay_neuron_size(lay+1) = size(w{lay},2);
        end
%         x_b = binvar(1,lay_neuron_size(1));

        %% Initializing the variables
        %Load the target spectra to be reproduced.
        % target = dataset_approx_spec(1362.72727,:);


        %coreset size
        input_size = 1; 

        % Define the variables and set the always active and always deactive relus.
        x{1} = sdpvar(input_size,lay_neuron_size(1));
        vector1 = x{1}(:, 1:20);
        vector2 = x{1}(:, 21:end);
        for lay =2:depth_ind-1
            x{lay} = sdpvar(input_size,lay_neuron_size(lay));
            z{lay-1} = binvar(input_size,lay_neuron_size(lay));
            out{lay-1} = x{lay-1} * w{lay-1} + repmat(b{lay-1},[input_size 1]);
        end
        x{depth_ind} = sdpvar(1,1);
        z{depth_ind-1} = binvar(1,1);
        out{depth_ind-1} = x{depth_ind-1} * w{depth_ind-1}(:,n_neuron) + b{depth_ind-1}(n_neuron);

        % last layer does not have relu!
        % x{5} = x{4} * w{4} + repmat(b{4},[input_size 1]);
        % Define the piecewise linear Relu constraints.
        constraints =[];
        for lay =1:depth_ind-2
            constraints = [constraints,
                x{lay+1} >= out{lay},...
                x{lay+1} >= 0, ...
                x{lay+1} <= repmat(upper_bound_all{lay+1},[input_size 1]).*z{lay}, ...
                x{lay+1} <= out{lay}-repmat(lower_bound_all{lay+1},[input_size 1]).*(1-z{lay}), ...
                ];
        end

        % Define the selection constraints.
        constraints = [constraints, -0.2<= x{1} , x{1} <= 0.2];
        constraints = [constraints, -0.2<=(vector1(:,2:end-1)-(vector1(:,3:end) + vector1(:,1:end-2))), (vector1(:,2:end-1)-(vector1(:,3:end) + vector1(:,1:end-2)))<=0.2];
        constraints = [constraints, -0.2<=(vector2(:,2:end-1)-(vector2(:,3:end) + vector2(:,1:end-2))), (vector2(:,2:end-1)-(vector2(:,3:end) + vector2(:,1:end-2)))<=0.2];
%         constraints = [constraints, 0 <= x{1} , x{1} <= repmat(x_b,[input_size 1]), sum(x_b)<=2];

        % Define the objective
        objective =   out{depth_ind-1};
        options = sdpsettings('solver','gurobi', 'gurobi.IntFeasTol', 1e-9, 'gurobi.Threads', 0, 'savesolveroutput',1,'gurobi.TimeLimit', 500);
        sol = optimize(constraints, objective, options);
        sol
        lower_bound = double(sol.solveroutput.result.objbound)-1e-6;

        % Define the objective
        objective =   -out{depth_ind-1};
        options = sdpsettings('solver','gurobi', 'gurobi.IntFeasTol', 1e-9, 'gurobi.Threads', 0, 'savesolveroutput',1,'gurobi.TimeLimit', 500);
        sol = optimize(constraints, objective, options);
        upper_bound = -double(sol.solveroutput.result.objbound)+1e-6;
 end
 


