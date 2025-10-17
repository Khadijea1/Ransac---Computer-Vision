function annotatedFrame = insertMarkerM(frame, points, markerType)
    % Définir la couleur verte
    color = [0, 1, 0];
    
    % Définir la taille fixe du marqueur
    markerSize = 5;

    % Si image en niveaux de gris, convertir en RGB
    if size(frame, 3) == 1
        frame = gray2rgb(frame);
    end

    % Copier l'image 
    annotatedFrame = frame;

    % Dimensions de l'image
    [hauteur, largeur, ~] = size(frame);

    % Ajouter les marqueurs
    for i = 1:size(points, 1)
        x =(points(i, 1)); 
        y =(points(i, 2));

        if x > 0 && x <= largeur && y > 0 && y <= hauteur
            if markerType == '+'
                for offset = -markerSize:markerSize
                    if x + offset > 0 && x + offset <= largeur
                        annotatedFrame(y, x + offset, :) = color;
                    end
                    if y + offset > 0 && y + offset <= hauteur
                        annotatedFrame(y + offset, x, :) = color;
                    end
                end
            end
        end
    end
end
