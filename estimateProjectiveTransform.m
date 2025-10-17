function tform = estimateProjectiveTransform(points1, points2)
    % Estimation d'une transformation projective
    tform = fitgeotrans(points1, points2, 'projective');
end
