import os, sys; sys.path.append(os.path.dirname(os.path.dirname(os.path.dirname(os.path.realpath(__file__)))))

import torch.nn as nn
import torch.optim as optim
from neural_network import dataset, loss, settings, test, train, utils

utils.set_seed(seed=settings.SEED)


def create_forward_network():
    return nn.Sequential(
        nn.Linear(in_features=11, out_features=50, bias=True),
        nn.ReLU(),
        nn.Linear(in_features=50, out_features=50, bias=True),
        nn.ReLU(),
        nn.Linear(in_features=50, out_features=50, bias=True),
        nn.ReLU(),
        nn.Linear(in_features=50, out_features=31, bias=True),
        nn.ReLU(),
    )


def train():
    forward_network = create_forward_network()
    forward_network.apply(fn=utils.custom_init_weights_and_biases)
    forward_network = forward_network.to(settings.DEVICE)

    training_tensor_datasets, testing_tensor_datasets = dataset.get_training_testing_tensor_datasets(
        tensor_dataset=dataset.create_tensor_dataset(
            dataset.load_tensor_from_mat_file(path='spectrum.mat', key='spectrum_adj'),
            dataset.load_tensor_from_mat_file(path='ink_dset.mat', key='ink_dset')
        ),
        train_split_ratio=0.8
    )
    training_data_loader = dataset.create_data_loader(tensor_dataset=training_tensor_datasets, batch_size=31, shuffle=True, pin_memory=True)
    testing_data_loader = dataset.create_data_loader(tensor_dataset=testing_tensor_datasets, batch_size=31, shuffle=True, pin_memory=True)

    optimizer = optim.Adam(forward_network.parameters(), lr=2*1e-3)
    criterion = loss.custom_RMSE_loss

    train.train_forward_network(
        model=forward_network,
        criterion=criterion,
        optimizer=optimizer,
        learning_rate=2*1e-3,
        learning_rate_decay=0.95,
        train_dataset_loader=training_data_loader,
        number_of_epochs=100
    )

    test.test_forward_network(
        model=forward_network,
        criterion=criterion,
        test_dataset_loader=testing_data_loader
    )

    utils.save_model(model=forward_network, path='contoning_net_test.ckpt')


def save_weights_and_biases():
    forward_network = create_forward_network()
    forward_network = utils.load_model(model=forward_network, path='contoning_net_test.ckpt')
    utils.save_model_weights_and_biases(model=forward_network, path=os.path.join(os.path.dirname(os.path.dirname(os.path.realpath(__file__))), 'MILP', 'contoning_net_w_b.mat'), key='w_numpy')
