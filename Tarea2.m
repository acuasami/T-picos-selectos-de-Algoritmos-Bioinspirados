% Parámetros
vars = 2;           % Número de variables
lb = [-5.12 -5.12]; % Límite inferior para cada variable
ub = [5.12 5.12];   % Límite superior para cada variable
prec = 5;           % Precisión para la codificación binaria
pop_size = 100;     % Tamaño de la población
max_gen = 200;      % Número máximo de generaciones
pc = 0.7;           % Probabilidad de cruzamiento
pm = 0.1;           % Probabilidad de mutación

% Calcular el número de bits para cada variable
num_bits = fix(log2((ub - lb) .* 10^prec) + 0.9);

% Generar población inicial aleatoria codificada en binario
pop = randi([0, 1], [pop_size, sum(num_bits)]);

% Ciclo principal de la simulación
for gen = 1:max_gen
    % Convertir individuos a números reales para la población inicial
    x = zeros(pop_size, 1);
    y = zeros(pop_size, 1);
    for i = 1:pop_size
        bits_x = pop(i, 1:num_bits(1));
        x(i) = lb(1) + (((bin2dec(num2str(bits_x))) * (ub(1) - lb(1))) / (2^num_bits(1) - 1));

        bits_y = pop(i, num_bits(1) + 1:sum(num_bits));
        y(i) = lb(2) + (((bin2dec(num2str(bits_y))) * (ub(2) - lb(2))) / (2^num_bits(2) - 1));
    end

    % Evaluar la función objetivo f(x, y) para la población inicial
    fitness = (20 + (x.^2 - 10*cos(2*pi*x)) + (y.^2 - 10*cos(2*pi*y)));

    % Cruzamiento elitista de dos puntos
    offspring = [];
    for i = 1:2:pop_size
        points = sort(randi([1, sum(num_bits)-1], 1, 2));
        parent1 = pop(i, :);
        parent2 = pop(i+1, :);
        child1 = [parent1(1:points(1)), parent2(points(1)+1:points(2)), parent1(points(2)+1:end)];
        child2 = [parent2(1:points(1)), parent1(points(1)+1:points(2)), parent2(points(2)+1:end)];
        offspring = [offspring; child1; child2];
    end

    % Mutación
    for i = 1:size(offspring, 1)
        for j = 1:size(offspring, 2)
            if rand() <= pm
                offspring(i, j) = bitxor(offspring(i, j), 1);
            end
        end
    end

    % Convertir hijos a números reales
    x_offspring = zeros(pop_size, 1);
    y_offspring = zeros(pop_size, 1);
    for i = 1:pop_size
        bits_x_offspring = offspring(i, 1:num_bits(1));
        x_offspring(i) = lb(1) + bin2dec(num2str(bits_x_offspring)) / (2^num_bits(1) - 1) * (ub(1) - lb(1));

        bits_y_offspring = offspring(i, num_bits(1)+1:end);
        y_offspring(i) = lb(2) + bin2dec(num2str(bits_y_offspring)) / (2^num_bits(2) - 1) * (ub(2) - lb(2));
    end

    % Evaluar la función objetivo f(x, y) para los hijos
    fitness_offspring = (20 + (x_offspring.^2 - 10*cos(2*pi*x_offspring)) + (y_offspring.^2 - 10*cos(2*pi*y_offspring)));

    % Combinar padres e hijos
    combined_pop = [pop; offspring];
    combined_fitness = [fitness; fitness_offspring];

    % Seleccionar los mejores individuos
    [~, sorted_indices] = sort(combined_fitness);
    pop = combined_pop(sorted_indices(1:pop_size), :);

    % Decodificación del mejor individuo
    x_best = zeros(pop_size, 1);
    y_best = zeros(pop_size, 1);
    for i = 1:pop_size
        bits_x_best = pop(i, 1:num_bits(1));
        x_best(i) = lb(1) + bin2dec(num2str(bits_x_best)) / (2^num_bits(1) - 1) * (ub(1) - lb(1));

        bits_y_best = pop(i, num_bits(1)+1:end);
        y_best(i) = lb(2) + bin2dec(num2str(bits_y_best)) / (2^num_bits(2) - 1) * (ub(2) - lb(2));
    end

    % Evaluar la nueva población en la función objetivo
    fitness_best = (20 + (x_best.^2 - 10*cos(2*pi*x_best)) + (y_best.^2 - 10*cos(2*pi*y_best)));

    % Selección del mejor individuo
    [best_fitness, best_index] = min(fitness_best);
    best_individual = pop(best_index,:);

    % Mostrar información relevante
    fprintf('Generación %d - Aptitud: %f\n', gen, best_fitness);
    fprintf('Individuo (x, y): (%f, %f)\n', x_best(best_index), y_best(best_index));
end
