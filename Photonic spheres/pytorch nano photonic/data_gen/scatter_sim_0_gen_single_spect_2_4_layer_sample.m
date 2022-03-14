% This generates the data for a single spectrum of a particle composed of
% alternating shells of silica and TiO2. The r list gives the list of thicknesses 
% in order from the center outward. The orders have been estimated based on how much
% loss was percieved as you go to higher orders. 
% Note that this is only for a silica and tio2 geometry. For
% JAggregates/more geometries, other files must be used. 
% Ensure that spherical_T_matrix and spherical_T_matrix/bessel are loaded. 
% varagin is UP TO 3 variables:
%      lambda_limit, eps, order
% lambda limit specifies the range. Eps the materials, Order the order to compute to. 

function spectrum = scatter_sim_0_gen_single_spect_specific_layers_ds10_v1(r,varargin)
lamLimit = 400;
orderLimit = 0;
epsIn = [];

lambda = linspace(lamLimit, 800, (800-lamLimit)+1)';
omega = 2*pi./lambda;
data = load('C:\Users\h128\Documents\projects\ScatterNet-master\ScatterNet-master\ScatterNet-master\spherical_T_matrix\data.mat');

eps_silver = interp1(data.omega_silver,data.epsilon_silver,omega);
eps_gold   = interp1(data.omega_gold,data.epsilon_gold,omega);
eps_silica = 2.04*ones(length(omega), 1);
my_lam = lambda./1000;
eps_tio2 = 5.913+(.2441)*1./(my_lam.*my_lam-.0803);
eps_water  = 1.77*ones(length(omega), 1);

%
eps_fake_1 = 2.14*ones(length(omega), 1);
eps_fake_2 = 2.21*ones(length(omega), 1);
eps_fake_3 = 3.14*ones(length(omega), 1);
eps_fake_4 = 4.913+(.1441)*1./(my_lam.*my_lam-.0603);
eps_fake_5 = 5.913+(.3441)*1./(my_lam.*my_lam-.1003);
eps_fake_6 = 6.913+(.2441)*1./(my_lam.*my_lam-.0703);

% load data on epsilon

if length(r) == 10
%     disp('len r = 4')
    eps = [eps_silica eps_tio2 eps_gold eps_silver eps_tio2 eps_fake_2 eps_fake_3 eps_fake_4 eps_fake_5 eps_silver];
    eps = [eps eps_water];
end
if length(r) == 9
%     disp('len r = 4')
    eps = [eps_silica eps_tio2 eps_gold eps_silver eps_fake_1 eps_fake_2 eps_fake_3 eps_fake_4 eps_fake_6];
    eps = [eps eps_water];
end
if length(r) == 4
%     disp('len r = 4')
    eps = [eps_silica eps_tio2 eps_gold eps_silver];
%     eps = [eps_fake_5 eps_fake_2 eps_fake_3 eps_fake_4];
    eps = [eps eps_water];
end
if length(r) == 3
%     disp('len r = 3')
      eps = [eps_silica eps_tio2 eps_silver];
%     eps = [eps_tio2 eps_silica eps_tio2];

    eps = [eps eps_water];
end
if length(r) == 2
%     disp('len r = 3')
      eps = [eps_silica eps_tio2 ];
%     eps = [eps_tio2 eps_silica eps_tio2];

    eps = [eps eps_water];
end


order = 18;

spectrum = total_cs(r,omega,eps,order)/(pi*sum(r)^2);