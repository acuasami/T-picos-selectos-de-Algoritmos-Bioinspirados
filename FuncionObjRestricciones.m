% Parámetros
variables = 2;
limite_inferior = [0 0];
limite_superior = [10 10];
precision = 0;
individuos = 100;
generacion_maxima = 200;
probabilidad_cruzamiento = 0.7;
probabilidad_mutacion = 0.1;
parametro_penalizacion = 10;

% Obtención del número de bits por variables
numero_bits = fix(log2((limite_superior - limite_inferior) .* 10^precision) + 0.9);

% Generación de la población inicial aleatoria codificada en binario
poblacion_inicial = randi([0, 1], [individuos, sum(numero_bits)]);

% Declaración de variables para almacenar aptitudes a lo largo de las generaciones
aptitudes_generaciones = zeros(generacion_maxima, individuos);

for generacion = 1:generacion_maxima

    % Decodificación de la población inicial a reales
    x_inicial = zeros(individuos, 1);
    y_inicial = zeros(individuos, 1);

    for i = 1:individuos
        bits_x_inicial = poblacion_inicial(i, 1:numero_bits(1));
        x_inicial(i) = limite_inferior(1) + (((bin2dec(num2str(bits_x_inicial))) * (limite_superior(1) - limite_inferior(1))) / (2^numero_bits(1) - 1));
        
        bits_y_inicial = poblacion_inicial(i, numero_bits(1) + 1:sum(numero_bits));
        y_inicial(i) = limite_inferior(2) + (((bin2dec(num2str(bits_y_inicial))) * (limite_superior(2) - limite_inferior(2))) / (2^numero_bits(2) - 1));
    end
    
    % Evaluación de la población inicial en la función objetivo
    aptitud_inicial = (40000*x_inicial) + (60000*y_inicial);


    % Evaluación de la penalización para cada individuo de la población inicial
    penalizacion_inicial = zeros(individuos, 1);

    for i = 1:individuos
        g1_inicial = x_inicial(i) + y_inicial(i) - 400;
        g2_inicial = 1200 - 2*x_inicial(i) - 4*y_inicial(i);
        g3_inicial = ((x_inicial(i) + y_inicial(i))*0.4) - x_inicial(i);
        penalizacion_inicial(i) = max(0, g1_inicial)^2 + max(0, g2_inicial)^2 + max(0, g3_inicial)^2;
    end
    
    % Cálculo de la función penalizada
    aptitud_penalizada_inicial = aptitud_inicial + (parametro_penalizacion * penalizacion_inicial);


    % Selección de padres sin sesgo
    padres_seleccionados = randperm(individuos, individuos);
    padres = poblacion_inicial(padres_seleccionados,:);
    aptitud_padres = aptitud_penalizada_inicial(padres_seleccionados);


    % Cruzamiento de dos puntos de los padres seleccionados
    hijos = [];

    for i = 1:2:individuos
        padre1 = padres(i,:);
        padre2 = padres(i+1,:);
        
        if rand() <= probabilidad_cruzamiento
            puntos_corte = sort(randi([1, sum(numero_bits)-1], 1, 2));
            hijo1 = [padre1(1:puntos_corte(1)), padre2(puntos_corte(1)+1:puntos_corte(2)), padre1(puntos_corte(2)+1:end)];
            hijo2 = [padre2(1:puntos_corte(1)), padre1(puntos_corte(1)+1:puntos_corte(2)), padre2(puntos_corte(2)+1:end)];
        else
            hijo1 = padre1;
            hijo2 = padre2;
        end
        hijos = [hijos; hijo1; hijo2];
    end
    

    % Mutación de los hijos
    for i = 1:size(hijos, 1)
        if rand() <= probabilidad_mutacion
            bit_a_mutar = randi([1, numel(hijos(i,:))]);
            hijos(i, bit_a_mutar) = bitxor(hijos(i, bit_a_mutar), 1);
        end
    end


    % Decodificación de los hijos a reales
    x_hijos = zeros(individuos, 1);
    y_hijos = zeros(individuos, 1);

    for i = 1:individuos
        bits_x_hijos = hijos(i, 1:numero_bits(1));
        x_hijos(i) = limite_inferior(1) + bin2dec(num2str(bits_x_hijos)) / (2^numero_bits(1) - 1) * (limite_superior(1) - limite_inferior(1));
        
        bits_y_hijos = hijos(i, numero_bits(1)+1:end);
        y_hijos(i) = limite_inferior(2) + bin2dec(num2str(bits_y_hijos)) / (2^numero_bits(2) - 1) * (limite_superior(2) - limite_inferior(2));
    end
    
    % Evaluación de los hijos en la función objetivo
    aptitud_hijos = (40000*x_hijos) + (60000*y_hijos);


    % Evaluación de la penalización para cada individuo de los hijos
    penalizacion_hijos = zeros(individuos, 1);

    for i = 1:individuos
        g1_hijos = x_hijos(i) + y_hijos(i) - 400;
        g2_hijos = 1200 - 2*x_hijos(i) - 4*y_hijos(i);
        g3_hijos = ((x_hijos(i) + y_hijos(i))*0.4) - x_hijos(i);
        penalizacion_hijos(i) = max(0, g1_hijos)^2 + max(0, g2_hijos)^2 + max(0, g3_hijos)^2;
    end
    
    % Cálculo de la función penalizada
    aptitud_penalizada_hijos = aptitud_hijos + (parametro_penalizacion * penalizacion_hijos);


    % Algoritmo de sustitución
    poblacion_final = [];
    aptitud_final = [];

    for i = 1:2:individuos
        % Familia
        familia = [padres(i:i+1,:); hijos(i:i+1,:)];
        % Aptitud de la familia en la función objetivo
        aptitud_familia = [aptitud_padres(i:i+1); aptitud_penalizada_hijos(i:i+1)];
        
        % Ordenamiento de la familia de mejor a peor
        [~, idx] = sort(aptitud_familia, 'ascend');
        % Ganadores de la familia conforman nueva población
        poblacion_final(i:i+1,:) = familia(idx(1:2),:);
        aptitud_final(i:i+1,1) = aptitud_familia(1:2);
    end
    
    % Almacenar aptitudes de la población final en cada generación
    aptitudes_generaciones(generacion, :) = aptitud_final';

    % Selección del mejor individuo de la población final
    [mejor_aptitud, indice_mejor] = min(aptitud_final);
    mejor_individuo = poblacion_final(indice_mejor,:);
    mejor_aptitud_redondeada = round(mejor_aptitud);
    
    % Decodificación del mejor individuo a valores reales
    x_mejor = limite_inferior(1) + bin2dec(num2str(mejor_individuo(1:numero_bits(1)))) / (2^numero_bits(1) - 1) * (limite_superior(1) - limite_inferior(1));
    y_mejor = limite_inferior(2) + bin2dec(num2str(mejor_individuo(numero_bits(1)+1:end))) / (2^numero_bits(2) - 1) * (limite_superior(2) - limite_inferior(2));
    
    % Mostrar valores de X e Y de la mejor solución
    %disp(['Mejor valor encontrado (generación ', num2str(generacion), '):']);
    %disp(['   X: ', num2str(x_mejor)]);
    %disp(['   Y: ', num2str(y_mejor)]);
end

% Encontrar el mejor valor encontrado
mejor_valor_encontrado = min(min(aptitudes_generaciones));

% Encontrar el peor valor encontrado
peor_valor_encontrado = max(max(aptitudes_generaciones));

% Calcular desviación estándar
desviacion_estandar = std(aptitudes_generaciones(:));

% Mostrar resultados finales
disp(' ');
disp(['Mejor valor encontrado: ', num2str(mejor_valor_encontrado)]);
disp(['Peor valor encontrado: ', num2str(peor_valor_encontrado)]);
disp(['Desviación estándar: ', num2str(desviacion_estandar)]);
