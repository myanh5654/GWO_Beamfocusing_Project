function cost = fitness_function(x, para, H_subcarrier)
    % Maps GWO vector 'x' to Beamforming Matrix 'W' and returns Cost (-Rate)
    
    % 1. Reshape vector x into Matrix W
    % x format: [Real_Part_Vector, Imag_Part_Vector]
    num_elements = para.N * para.K;
    
    w_real = x(1:num_elements);
    w_imag = x(num_elements+1:end);
    
    W = reshape(w_real + 1j*w_imag, [para.N, para.K]);
    
    % 2. Apply Power Constraint
    % If power exceeds Pt, normalize it. 
    % Note: In some FDA implementations, penalty is used. Here we use direct normalization.
    P_current = norm(W, 'fro')^2;
    if P_current > para.Pt
        W = W / sqrt(P_current) * sqrt(para.Pt);
    end
    
    % 3. Calculate Rate for this subcarrier
    % Logic adapted from 'rate_single_carrier.m' / 'rate_fully_digital.m'
    R_sum = 0;
    for k = 1:para.K
        hk = H_subcarrier(:, k); % Channel vector for user k
        wk = W(:, k);            % Beamforming vector for user k
        
        % Interference Calculation
        P_I = W; 
        P_I(:, k) = []; % Remove user k's beamformer
        
        % Interference + Noise Term (Based on rate_fully_digital.m formula)
        % Imk = norm(hmk'*P_I)^2 + norm(Wm, 'fro')^2/para.Pt; 
        % Note: The term norm(Wm,'fro')^2/para.Pt in the original code seems to be 
        % a regularization or noise scaling term specific to that paper.
        % We keep it to be consistent with the original objective.
        
        Imk = norm(hk' * P_I)^2 + norm(W, 'fro')^2 / para.Pt; 
        
        % SINR part
        signal = abs(hk' * wk)^2;
        
        R_sum = R_sum + log2(1 + signal / Imk);
    end
    
    % 4. Return Cost (Negative Rate because GWO minimizes)
    cost = -R_sum;
end