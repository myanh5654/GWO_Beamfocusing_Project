function [Alpha_score, Alpha_pos, Convergence_curve] = GWO_Hybrid_Paper(SearchAgents_no, Max_iter, lb, ub, dim, fobj)
    % --- HYBRID GWO-PSO (Theo tài liệu Scientific Reports 2023) ---
    % Reference: Hybrid GWO-PSO based optimal placement... Equation (31) & Fig 4
    
    % 1. Khởi tạo
    Alpha_pos = zeros(1, dim); Alpha_score = inf; 
    Beta_pos = zeros(1, dim);  Beta_score = inf;
    Delta_pos = zeros(1, dim); Delta_score = inf;
    
    % Khởi tạo vị trí và VẬN TỐC (Velocity)
    Positions = initialization(SearchAgents_no, dim, ub, lb);
    Velocity = zeros(SearchAgents_no, dim); 
    
    Convergence_curve = zeros(1, Max_iter);
    l = 0; 
    
    % Tham số từ Table 2 của bài báo 
    w_max = 0.9; 
    w_min = 0.4;
    c1 = 0.5; % Hệ số học hỏi từ Alpha
    c2 = 0.5; % Hệ số học hỏi từ Beta
    c3 = 0.5; % Hệ số học hỏi từ Delta (Bài báo dùng hằng số chung)
    
    while l < Max_iter
        for i = 1:size(Positions, 1)
            % Xử lý biên (Boundary handling)
            Flag4ub = Positions(i, :) > ub;
            Flag4lb = Positions(i, :) < lb;
            Positions(i, :) = (Positions(i, :) .* (~(Flag4ub + Flag4lb))) + ub .* Flag4ub + lb .* Flag4lb;
            
            % Tính hàm mục tiêu
            fitness = fobj(Positions(i, :));
            
            % Cập nhật Alpha, Beta, Delta
            if fitness < Alpha_score
                Alpha_score = fitness; Alpha_pos = Positions(i, :);
            end
            if fitness > Alpha_score && fitness < Beta_score
                Beta_score = fitness; Beta_pos = Positions(i, :);
            end
            if fitness > Alpha_score && fitness > Beta_score && fitness < Delta_score
                Delta_score = fitness; Delta_pos = Positions(i, :);
            end
        end
        
        % Cập nhật tham số a (GWO) và w (Inertia Weight của PSO)
        a = 2 - l * ((2) / Max_iter); 
        
        % Công thức (31) trong bài báo: w giảm tuyến tính [cite: 502]
        w = w_max - l * ((w_max - w_min) / Max_iter);
        
        for i = 1:size(Positions, 1)
            for j = 1:size(Positions, 2)
                
                % --- BƯỚC 1: TÍNH 3 VỊ TRÍ GỢI Ý CỦA GWO ---
                r1 = rand(); r2 = rand();
                A1 = 2 * a * r1 - a; C1 = 2 * r2; 
                D_alpha = abs(C1 * Alpha_pos(j) - Positions(i, j)); 
                X1 = Alpha_pos(j) - A1 * D_alpha; 
                
                r1 = rand(); r2 = rand();
                A2 = 2 * a * r1 - a; C2 = 2 * r2; 
                D_beta = abs(C2 * Beta_pos(j) - Positions(i, j)); 
                X2 = Beta_pos(j) - A2 * D_beta; 
                
                r1 = rand(); r2 = rand();
                A3 = 2 * a * r1 - a; C3 = 2 * r2; 
                D_delta = abs(C3 * Delta_pos(j) - Positions(i, j)); 
                X3 = Delta_pos(j) - A3 * D_delta; 
                
                % --- BƯỚC 2: CẬP NHẬT VẬN TỐC THEO LOGIC LAI (Figure 4) ---
                % Thay vì lấy trung bình cộng, ta dùng vận tốc hướng về X1, X2, X3
                % V_new = w*V_old + c1*r1*(X1 - X) + c2*r2*(X2 - X) + c3*r3*(X3 - X)
                
                r_v1 = rand(); r_v2 = rand(); r_v3 = rand();
                
                term1 = c1 * r_v1 * (X1 - Positions(i, j));
                term2 = c2 * r_v2 * (X2 - Positions(i, j));
                term3 = c3 * r_v3 * (X3 - Positions(i, j));
                
                Velocity(i, j) = w * Velocity(i, j) + term1 + term2 + term3;
                
                % --- BƯỚC 3: CẬP NHẬT VỊ TRÍ ---
                Positions(i, j) = Positions(i, j) + Velocity(i, j);
            end
        end
        
        l = l + 1;
        Convergence_curve(l) = Alpha_score;
    end
end

function Positions = initialization(SearchAgents_no, dim, ub, lb)
    Boundary_no = size(ub, 2);
    if Boundary_no == 1
        Positions = rand(SearchAgents_no, dim) .* (ub - lb) + lb;
    else
        for i = 1:dim
            ub_i = ub(i);
            lb_i = lb(i);
            Positions(:, i) = rand(SearchAgents_no, 1) .* (ub_i - lb_i) + lb_i;
        end
    end
end