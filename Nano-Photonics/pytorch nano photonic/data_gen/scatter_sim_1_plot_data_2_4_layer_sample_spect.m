% This file is namely for display purposes. It will graph the outputs to see what all the training examples look like.
% Note that this file is fairly hand-crafted. To change it you will have to modify the list of v1,v2,v3, etc.
% This will generate all permutations of v1....v5. Be warned: This will
% grow quickly and is not meant to graph substantial amounts of data. 

addpath 'spherical_T_matrix';
addpath 'spherical_T_matrix/bessel';


data = load('data.mat');
lambda = linspace(400, 800, 401)';
%order = 3 %Override the order (if you want)

values = [];
myspects = [];
%Ranges for most inner thickness

v1 = 30
v2 = 0
v3 = 0
v4 = 0
v5 = 40
v6 = 0
v7 = 0
v8 = 0
v9 = 0
v10 = 70

x=[v1 ,v5] % 2 layer 1
% x=[v1 ,v3] % 2 layer 2
%  x=[v1 ,v5,v10] % 3 layer 1
% x=[v1 ,v2,v3,v4] % 3 layer 2
% x=[v1 ,v2,v3,v4] % 4 layer 1
% x=[v1 ,v2,v3,v4] % 4 layer 2
disp('x4')
disp(x)
% spect = scatter_sim_0_gen_single_spect_specific_layers_test(x)*(pi*sum(x)^2)./(3*lambda.*lambda)*2*pi;
spect = scatter_sim_0_gen_single_spect_2_4_layer_sample(x)*(pi*sum(x)^2)./(3*lambda.*lambda)*2*pi;
myspects = [myspects spect(1:1:401,1)];
% myname = num2str(strcat(num2str(v1),'--',num2str(v2),'--',num2str(v3),'--',num2str(v4)));
myname = num2str(strcat(num2str(v1),'--',num2str(v5),'--',num2str(v10)));
values = [values , string(myname)];


% x=[v1 ,v2,v3,v4,v5,v6,v7,v8,v9,v10]
% disp('x10')
% disp(x)
% % spect = scatter_sim_0_gen_single_spect_specific_layers_test(x)*(pi*sum(x)^2)./(3*lambda.*lambda)*2*pi;
% spect = scatter_sim_0_gen_single_spect_2_4_layer_sample(x)*(pi*sum(x)^2)./(3*lambda.*lambda)*2*pi;
% myspects = [myspects spect(1:1:401,1)];
% myname = num2str(strcat(num2str(v1),'--',num2str(v2),'--',num2str(v3),'--',num2str(v4),'--',num2str(v5),'--',num2str(v6),'--',num2str(v7),'--',num2str(v8),'--',num2str(v9),'--',num2str(v10)));
% %myname = num2str(strcat(num2str(v1),'--',num2str(v10)));
% values = [values , string(myname)];

fid = 'C:\Users\h128\Documents\projects\ScatterNet-master\ScatterNet-master\ScatterNet-master\results\3_layer_sample_30_40_70.xlsx';
% write to the file 
% writetable(array2table(myspects),fid)


%mylist=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
hold on
plot(lambda(1:1:401),myspects);
%plot(lambda(1:2:501),mylist)

%set(gca,'Color',[0.0 0.0 0.0]);
xlabel('Wavelength (nm)');
ylabel('\sigma/\pi r^2');
title('Data Set Samples');
legend(values)
hold off