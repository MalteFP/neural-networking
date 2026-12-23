extends Node

func _ready() -> void:
	var network = Neural_Network.new([2, 2, 1])
	network.weights = [[[2, 3], [1, -1]], [[4, -2]]]
	network.biases = [[-1, 0], [1]]
	var new = network.copy()
	new.mutate(1.0, 0.5)
	print(network.biases)
	print(network.weights)
	print(new.biases)
	print(new.weights)
