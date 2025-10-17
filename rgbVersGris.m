function image_gris = rgbVersGris(image_rgb)

    % Extraction des composantes de couleur
    r = image_rgb(:, :, 1);    % Extraction de la composante rouge
    g = image_rgb(:, :, 2);    % Extraction de la composante verte
    b = image_rgb(:, :, 3);    % Extraction de la composante bleue

    % Conversion en niveaux de gris (formule standard)
    image_gris = 0.2989 * r + 0.5870 * g + 0.1140 * b;
end