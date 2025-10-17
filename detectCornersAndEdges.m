function [corners] = detectCornersAndEdges(I, k, threshold_corner, sigma)
    % Vérifier que l'image est en niveaux de gris
    if size(I, 3) == 3
        I = rgb2gray(I);  % Convertir en niveaux de gris si nécessaire
    end
    I = double(I); % Convertir en double pour les calculs

    % === Étape 1 : Calcul des gradients ===
    Gx = fspecial('sobel');  % Filtre Sobel pour le gradient horizontal
    Gy = Gx';  % Filtre Sobel pour le gradient vertical
    Ix = conv2(I, Gx, 'same');  % Gradient horizontal
    Iy = conv2(I, Gy, 'same');  % Gradient vertical

    % === Étape 2 : Produits des dérivées ===
    Ix2 = Ix.^2;
    Iy2 = Iy.^2;
    Ixy = Ix .* Iy;
    % === Étape 3 : Lissage avec un filtre gaussien ===
    G = fspecial('gaussian', [ceil(6*sigma), ceil(6*sigma)], sigma);
    Sx2 = conv2(Ix2, G, 'same');  % Gradient horizontal lissé
    Sy2 = conv2(Iy2, G, 'same');  % Gradient vertical lissé
    Sxy = conv2(Ixy, G, 'same');  % Gradient mixte lissé
    % === Étape 4 : Calcul de la réponse Harris ===
    R = (Sx2 .* Sy2 - Sxy.^2) - k * (Sx2 + Sy2).^2;
    R = R / max(R(:));  % Normalisation entre 0 et 1
    % === Étape 5 : Seuillage pour détecter les coins ===
    corners = R > threshold_corner;  % Créer une image binaire avec les coins
    % === Résultat final ===
    [y, x] = find(corners);  % Trouver les indices des coins détectés
    corners = [x, y];  % Renvoyer les coordonnées des coins détectés
end