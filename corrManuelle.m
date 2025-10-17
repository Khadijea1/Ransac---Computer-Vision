% --- Fonction pour correspondance manuelle ---
function pairesIdx = corrManuelle(descPrev, descCurr) 
    % Trouver des correspondances en utilisant la distance euclidienne
    nPrev = size(descPrev, 1); % Nombre de descripteurs dans l'image précédente : Chaque ligne correspond à un descripteur
    nCurr = size(descCurr, 1); % Nombre de descripteurs dans l'image courante
    dist = zeros(nPrev, nCurr); % Matrice pour stocker les distances entre tous les descripteurs

    % Calculer la distance euclidienne entre tous les descripteurs
    for i = 1:nPrev
        for j = 1:nCurr
            dist(i, j) = norm(descPrev(i, :) - descCurr(j, :));
        end
    end

    % Trouver les paires avec la plus petite distance
    [distMinCurr, idxCurr] = min(dist, [], 2); % Correspondance pour chaque point précédent
    [distMinPrev, idxPrev] = min(dist, [], 1); % Correspondance pour chaque point courant

    % Conserver les correspondances réciproques
    pairesIdx = [];
    for i = 1:nPrev
        if idxPrev(idxCurr(i)) == i
            pairesIdx = [pairesIdx; i, idxCurr(i)];
        end
    end
end
