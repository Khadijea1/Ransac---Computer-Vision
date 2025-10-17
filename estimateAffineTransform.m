function tform = estimateAffineTransform(points1, points2)
    % Estimation d'une transformation affine
    tform = fitgeotrans(points1, points2, 'affine');
end