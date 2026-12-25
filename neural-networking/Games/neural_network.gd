extends RefCounted
class_name Neural_Network

var layer_sizes: Array
var weights: Array = []
var biases: Array = []


func _init(l_s: Array) -> void:
	layer_sizes = l_s
	for layer in range(1, layer_sizes.size()):
		var layer_size = layer_sizes[layer]
		var layer_biases = []
		var layer_weights = []
		for neuron in range(layer_size):
			layer_biases.append(0.0)
			var neuron_weights = []
			for n in range(layer_sizes[layer - 1]):
				neuron_weights.append(randf_range(-1, 1) / sqrt(layer_sizes[layer - 1]))
			layer_weights.append(neuron_weights)
		biases.append(layer_biases)
		weights.append(layer_weights)


func forward(current: Array[float]) -> Array[float]:
	var result: Array[float]
	for layer in range(1, layer_sizes.size()):
		var layer_size = layer_sizes[layer]
		var layer_biases = biases[layer - 1]
		var layer_weights = weights[layer - 1]
		result = []
		for neuron in range(layer_size):
			var neuron_weights = layer_weights[neuron]
			var sum = layer_biases[neuron]
			for pn in range(layer_sizes[layer - 1]):
				sum +=  current[pn] * neuron_weights[pn]
			result.append(tanh(sum))
		current = result
	return current


func copy() -> Neural_Network:
	var network := Neural_Network.new(layer_sizes)
	network.biases = biases.duplicate(true)
	network.weights = weights.duplicate(true)
	return network


func mutate(rate: float, strength: float) -> void:
	for layer in range(biases.size()):
		for neuron in range(biases[layer].size()):
			if randf() <= rate:
				biases[layer][neuron] += randf_range(-strength, strength)
	for layer in range(weights.size()):
		for neuron in range(weights[layer].size()):
			for pn in range(weights[layer][neuron].size()):
				if randf() <= rate:
					weights[layer][neuron][pn] += randf_range(-strength, strength)


func save_brain(path, score) -> void:
	var file = FileAccess.open(path, FileAccess.WRITE)
	var data: Dictionary = {
		"score": score,
		"layer_sizes": layer_sizes,
		"biases": biases,
		"weights": weights
	}
	file.store_var(data)

func write_brain(data: Dictionary) -> void:
	layer_sizes = data["layer_sizes"]
	biases = data["biases"]
	weights = data["weights"]

static func load_brain(path):
	if not FileAccess.file_exists(path):
		return null
	var file = FileAccess.open(path, FileAccess.READ)
	return file.get_var()
