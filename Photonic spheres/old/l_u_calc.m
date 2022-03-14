function  [upper_bound, lower_bound] = l_u_calc(w_numpy)
    input_size = 1; 
	net_ind = size(w_numpy,2);
	depth_ind = net_ind/2;

	lay_neuron_size(1) = size(double(w_numpy{1})',1);
     
    
	for lay =1:depth_ind
		w{lay} = double(w_numpy{2*lay-1})';
		b{lay} = double(w_numpy{2*lay});
		lay_neuron_size(lay+1) = size(w{lay},2);
	end


	lower_bound{1} = 0;
	upper_bound{1} = 1;

	%% Initializing the variables
	% ub and lb for the first layer


	x{1} = sdpvar(input_size,lay_neuron_size(1));
	for lay =2:depth_ind+1
		x{lay} = sdpvar(input_size,lay_neuron_size(lay));
		out{lay-1} = x{lay-1} * w{lay-1} + b{lay-1};
	end


	for lay =2:depth_ind+1
		constraints = [
			max(lower_bound{lay-1},0) <= x{lay-1}, ...
			x{lay-1} <= max(upper_bound{lay-1},0), ...
		];
		
		for neuron=1:lay_neuron_size(lay)
			% lower bound
			objective =  out{lay-1}(neuron);
			options = sdpsettings('solver','gurobi','gurobi.IntFeasTol', 1e-9,'verbose',0);
			sol = optimize(constraints, objective, options);
			if sol.problem == 0
				lower_bound{lay}(neuron) = double(objective);
                lower_bound{lay}(neuron) = lower_bound{lay}(neuron) - 0.0001;
			else
				lower_bound{lay}(neuron) = NaN;
			end
			% upper bound
			objective =  -out{lay-1}(neuron);
			options = sdpsettings('solver','gurobi', 'gurobi.IntFeasTol', 1e-9,'verbose',0);
			sol = optimize(constraints, objective, options);
			if sol.problem == 0
				upper_bound{lay}(neuron) = double(-objective);
                upper_bound{lay}(neuron) = upper_bound{lay}(neuron) + 0.0001;
			else
				upper_bound{lay}(neuron) = NaN;
			end
			
		end
		
	end
end

