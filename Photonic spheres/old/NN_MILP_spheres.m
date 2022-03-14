%% Load
% load('Z:\Neural Computational Design\Paper Material\Relu_color ramp\Epson Relu\numpy_w_b.mat')
% clear
% load('\\winfs-inf\HPS\NavidCAM\work\thesis\Navid\CAM\Mixed Integer Ink Selection\neuralnet_new\Clean final version\dataset_approx_spec.mat')


%% Test vals

%calculate the upper and lower bound
% target = dataset_approx_spec(1500,:);
% rng(3)
% data = rand(1,10);
% [38, 0, 65, 35, zeros(1,6)]/70
% target = double(SimpleNeuralNet([0.42, 0, 0.92, 0.59, zeros(1,6)],w_numpy));
% target = double(SimpleNeuralNet(data,w_numpy));
target = target_spec(6,:);
w_b_net = w_numpy;
% [u_h, l_h] = l_u_calc(w_b_net);
net_ind = size(w_b_net,2);
depth_ind = net_ind/2;
    
lay_neuron_size(1) = size(double(w_b_net{1})',1);

for lay =1:depth_ind
    w{lay} = double(w_b_net{2*lay-1})';
    b{lay} = double(w_b_net{2*lay});
    lay_neuron_size(lay+1) = size(w{lay},2);
end


%% Initializing the variables



% x_b = binvar(1,lay_neuron_size(1));
input_size = size(1,1);
% x_in = intvar(input_size,lay_neuron_size(1));
% x{1} = x_in/7;
% x{1} = data;
x{1} = sdpvar(input_size,lay_neuron_size(1));
for lay =2:depth_ind
    x{lay} = sdpvar(input_size,lay_neuron_size(lay));
    z{lay-1} = binvar(input_size,lay_neuron_size(lay));
    out{lay-1} = x{lay-1} * w{lay-1} + repmat(b{lay-1},[input_size 1]);
    %Fix stable ReLUs
    if sum(l_h{lay}>0)~=0
        %         z{lay-1}(l_h{lay}>0) = 1;
        assign((z{lay-1}(l_h{lay}>0)),ones(size(z{lay-1}(l_h{lay}>0))))
        x{lay}(l_h{lay}>0) = out{lay-1}(l_h{lay}>0);
    end
    if sum(u_h{lay}<0)~=0
        %         z{lay-1}(u_h{lay}<0) = 0;
        assign((z{lay-1}(u_h{lay}<0)),zeros(size(z{lay-1}(u_h{lay}<0))))
        %         x{lay}(u_h{lay}<0) = 0;
        assign((x{lay}(u_h{lay}<0)),zeros(size(x{lay}(u_h{lay}<0))))
    end

end

x{depth_ind+1} = x{depth_ind} * w{depth_ind} + repmat(b{depth_ind},[input_size 1]);
constraints =[];
for lay =1:depth_ind-1
    constraints = [constraints,
        x{lay+1} >= out{lay},...
        x{lay+1} >= 0, ...
        x{lay+1} <= repmat(u_h{lay+1},[input_size 1]).*z{lay}, ...
        x{lay+1} <= out{lay}-repmat(l_h{lay+1},[input_size 1]).*(1-z{lay}), ...
        ];
end

% constraints = [constraints, 0 <= x{1} , x{1} <= repmat(x_b,[input_size 1]), sum(x_b)<=4];
constraints = [0 <= x{1}, x{1} <=1, constraints ];
% constraints = [0 <= x_in, x_in <=7*repmat(x_b,[input_size 1]), sum(x_b)<=4, constraints ];
tic
% Piece wise linear sine
% Define the objective
objective =   sum(sum(abs(x{depth_ind+1}-target)));

options = sdpsettings('solver','gurobi', 'gurobi.IntFeasTol', 1e-9, 'gurobi.Threads', 8, 'gurobi.MIPFocus', 1);
% ,'gurobi.TimeLimit', '1000'
sol = optimize(constraints, objective, options);
%     reproduced_spec(sample_num,:) = double(x{end});
calc_time= toc;
    

