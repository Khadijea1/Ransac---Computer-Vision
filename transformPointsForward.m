function transformed_points = transformPointsForward(tform, points)
    % Utilisation correcte de la transformation géométrique
    transformed_points = tform.transform(points); % Utilisez la méthode appropriée pour tform
end