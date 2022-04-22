import numpy as np
import torch
from NN_metamaterial_model import NN_metamaterial
import scipy.io as sio




# Load the forward model
input_size = 8
hidden_size = [500,500, 500, 500]
Forward_model = NN_metamaterial(input_size, hidden_size, 150)
Forward_model.load_state_dict(torch.load('Metamaterial_4lay_500.ckpt'))
Forward_model.eval()
# Extract the parameters (weights and biases) from the model.
w = list(Forward_model.parameters())


# Convert pytorch tensor to numpy
w_numpy = []
for tensor in w:
    w_numpy.append(tensor.detach().numpy())


w_numpy.append(Forward_model.bn1.running_mean.detach().numpy())
w_numpy.append(Forward_model.bn1.running_var.detach().numpy())

w_numpy.append(Forward_model.bn2.running_mean.detach().numpy())
w_numpy.append(Forward_model.bn2.running_var.detach().numpy())

w_numpy.append(Forward_model.bn3.running_mean.detach().numpy())
w_numpy.append(Forward_model.bn3.running_var.detach().numpy())

w_numpy.append(Forward_model.bn4.running_mean.detach().numpy())
w_numpy.append(Forward_model.bn4.running_var.detach().numpy())




# Save weights and biases as matlab file
# np.save('numpy_w_b', w_numpy)
sio.savemat('NN_metamaterial_4lay_500_w_b.mat', {'w_b_model':w_numpy})