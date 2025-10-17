% Charger la vidéo
videoFile = 'vy.mp4'; % Remplacez par le nom de votre vidéo
videoReader = VideoReader(videoFile);

% Initialiser un objet pour écrire la vidéo
outputVideoFile = 'Vidéo_créée.mp4';
videoWriter = VideoWriter(outputVideoFile, 'MPEG-4');
videoWriter.FrameRate = videoReader.FrameRate; % Garder la même fréquence d'image
open(videoWriter);

% Lire la première frame pour l'initialisation
frame1 = readFrame(videoReader);
frame1 = im2double(frame1);
[hauteurImage, largeurImage, ~] = size(frame1);

% Convertir la première frame en niveaux de gris
grayimage = rgbVersGris(frame1);

% Sauvegarder la première frame telle quelle
writeVideo(videoWriter, frame1);

% Parcourir les frames pour les stabiliser
while hasFrame(videoReader)
    % Lire la frame suivante
    frame2 = readFrame(videoReader);
    frame2 = im2double(frame2);

    % Convertir la frame suivante en niveaux de gris
    currentGrayFrame = rgbVersGris(frame2);
    
    k = 0.05; % Coefficient de Harris
    threshold_corner = 0.1; % Augmenter ce seuil pour réduire les faux positifs
    sigma = 1.5; % Sigma pour le filtre gaussien
    min_dist = 10; % Distance minimale entre deux coins (en pixels)


     % Détecter les coins et les bords dans la frame précédente
    [cornersPrev] = detectCornersAndEdges(grayimage, k, threshold_corner, sigma);

    % Détecter les coins et les bords dans la frame courante
    [cornersCurr] = detectCornersAndEdges(currentGrayFrame, k, threshold_corner, sigma);

    
    % Définir les paramètres pour extractManualFeatures
    patchSize = 8; % Taille des patches pour les descripteurs
    % Extraire les descripteurs de points pour correspondance
    [featuresPrev, validPointsPrev] = extractManualFeatures(grayimage, cornersPrev, patchSize);
    [featuresCurr, validPointsCurr] = extractManualFeatures(currentGrayFrame, cornersCurr, patchSize);

    % Trouver les correspondances entre les points
    indexPairs = corrManuelle(featuresPrev, featuresCurr);
    matchedPointsPrev = validPointsPrev(indexPairs(:, 1), :);
    matchedPointsCurr = validPointsCurr(indexPairs(:, 2), :);
    
     % Convertir les objets de points en tableaux de coordonnées

     % Utiliser RANSAC pour estimer la transformation projective
    [tform, inlierIdx] = estimateGeometricTransform2D_custom(matchedPointsCurr, matchedPointsPrev, ...
                                                      'projective', 'MaxDistance', 2);

    % Points valides (inliers)
    inlierPointsCurr = matchedPointsCurr(inlierIdx, :);

    % Points non valides (outliers)
    outlierPointsCurr = matchedPointsCurr(~inlierIdx, :);

    % Annoter la frame courante avec des points non valides affichés comme des signes plus
    annotatedFrame = insertMarkerM(frame2, outlierPointsCurr, '+'); 



    % Écrire la frame stabilisée dans la vidéo de sortie
    writeVideo(videoWriter, annotatedFrame);

    % Mettre à jour la frame précédente
    grayimage = currentGrayFrame;
end

% Finaliser et fermer la vidéo
close(videoWriter);

disp('Vidéo créée avec succès !'); 