function [features, validPoints] = extractManualFeatures(image, points, patchSize)
    % image : Image en niveaux de gris
    % points : Coordonnées des points d'intérêt (Nx2, avec [x, y])
    % patchSize : Taille du patch autour de chaque point

    halfSize = floor(patchSize / 2);
    features = []; % Matrice des descripteurs
    validPoints = []; % Points avec des patches valides

    % Parcourir les points donnés
    for i = 1:size(points, 1)
        x = points(i, 1);
        y = points(i, 2);

        % Vérifier si le patch est entièrement dans l'image
        if x > halfSize && x <= size(image, 2) - halfSize && ...
           y > halfSize && y <= size(image, 1) - halfSize
           
            % Extraire le patch autour du point
            patch = image(y-halfSize:y+halfSize, x-halfSize:x+halfSize);
            
            % Aplatir le patch en un vecteur (descripteur)
            features = [features; patch(:)'];
            
            % Ajouter le point aux points valides
            validPoints = [validPoints; x, y];
        end
    end
end