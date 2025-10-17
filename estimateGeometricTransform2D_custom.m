function [tform, inliers] = estimateGeometricTransform2D_custom(points1, points2, transformationType, varargin)
    % ESTIMATEGEOMETRICTRANSFORM2D_CUSTOM Estime une transformation géométrique 2D avec RANSAC
    %
    % Inputs:
    %   points1      - Points source (N x 2 matrice)
    %   points2      - Points destination (N x 2 matrice)
    %   transformationType - Type de transformation ('affine' ou 'projective')
    %
    % Optional Parameters:
    %   'MaxDistance'    - Distance maximale pour considérer un point comme inlier
    %   'Confidence'     - Niveau de confiance pour RANSAC
    %   'MaxNumTrials'   - Nombre maximum d'itérations
    %
    % Outputs:
    %   tform         - Matrice de transformation
    %   inliers       - Masque logique des points inliers

    % Paramètres par défaut
    p = inputParser;
    addParameter(p, 'MaxDistance', 2);
    addParameter(p, 'Confidence', 0.99);
    addParameter(p, 'MaxNumTrials', 50);
    parse(p, varargin{:});
    params = p.Results;

    % Validation des entrées
    validateattributes(points1, {'numeric'}, {'2d', 'ncols', 2}, mfilename, 'points1');
    validateattributes(points2, {'numeric'}, {'2d', 'ncols', 2}, mfilename, 'points2');
    
    if size(points1, 1) ~= size(points2, 1)
        error('Les ensembles de points doivent avoir le même nombre de points');
    end

    % Sélection de la méthode de transformation
    switch lower(transformationType)
        case 'affine'
            tform_func = @estimateAffineTransform;
            min_points = 3;
        case 'projective'
            tform_func = @estimateProjectiveTransform;
            min_points = 4;
        otherwise
            error('Type de transformation non supporté. Choisissez "affine" ou "projective".');
    end

    % Initialisation des variables RANSAC
    num_points = size(points1, 1);
    best_tform = [];
    max_inliers = 0;
    
    % Paramètres RANSAC
    max_trials = params.MaxNumTrials;
    max_distance = params.MaxDistance;
    confidence = params.Confidence;

    % Boucle RANSAC
    trial = 0;
    while trial < max_trials
        % Sélection aléatoire de points minimaux
        sample_idx = randperm(num_points, min_points);
        sample_points1 = points1(sample_idx, :);
        sample_points2 = points2(sample_idx, :);
        
        % Estimation de la transformation
        try
            current_tform = tform_func(sample_points1, sample_points2);
        catch
            trial = trial + 1;
            continue;
        end
        
        % Transformation des points
        transformed_points = transformPointsForward(current_tform, points1);
        
        % Calcul des distances
        distances = sqrt(sum((transformed_points - points2).^2, 2));
        
        % Identification des inliers
        inliers_mask = distances < max_distance;
        num_current_inliers = sum(inliers_mask);
        
        % Mise à jour de la meilleure transformation
        if num_current_inliers > max_inliers
            max_inliers = num_current_inliers;
            best_tform = current_tform;
            
            % Estimation du nombre d'essais nécessaires
            w = num_current_inliers / num_points;
            p_no_outliers = 1 - (1 - w^min_points)^trial;
            if p_no_outliers > confidence
                break;
            end
        end
        
        trial = trial + 1;
    end
    
    % Vérification du résultat
    if isempty(best_tform)
        error('Impossible de trouver une transformation satisfaisante');
    end
    
    % Estimation finale avec tous les inliers
    transformed_points = transformPointsForward(best_tform, points1);
    inliers = sqrt(sum((transformed_points - points2).^2, 2)) < max_distance;
    tform = tform_func(points1(inliers, :), points2(inliers, :));
end