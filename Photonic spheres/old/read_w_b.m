path = 'Z:\Neural Computational Design\Paper Material\Photonic spheres\10_layer_tio2_2hidden\';

for i=1:3
    w_b{2*i-1} = load([path sprintf('w_%d.txt',i-1)]);
    w_b{2*i-1} = w_b{2*i-1}';
    w_b{2*i} = load([path sprintf('b_%d.txt',i-1)]);
    w_b{2*i} = w_b{2*i}';
end