
function F = SimpleNeuralNet(x,w_b)

% F = max(0,max(0,max(0,max(0,max(0, x * w_0 + b_0') * w_1 + b_1') * w_2 + b_2') * w_3 + b_3') * w_4 + b_4');

F = x;
for i=1:size(w_b,2)/2-1
    F = max(0, F*w_b{2*i-1}' + w_b {2*i});
end
i = size(w_b,2)/2;
F = F*w_b{2*i-1}' + w_b {2*i};
    
