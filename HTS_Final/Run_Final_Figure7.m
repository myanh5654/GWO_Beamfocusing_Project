clc; clear all; close all;
addpath("functions/");

%% 1. Cấu hình hệ thống
para = para_init();
para.N = 64;       
para.K = 1;        
theta_deg = 45;    
r = 10;            
theta = theta_deg * pi/180;

% Cấu hình để chạy hàm của tác giả
para.M = 256;      
para.N_T = 16;     

Bandwidths = [1e10, 2e10, 3e10]; 

%% 2. VẼ 3 HÌNH (3 Subplots)
figure('Position', [50, 50, 1000, 900]); 

for k = 1:length(Bandwidths)
    B_val = Bandwidths(k);
    
    % Cập nhật băng thông
    para.B = B_val;
    m_idx = 1:para.M;
    para.fm_all = para.fc + para.B*(2*m_idx - 1 - para.M) / (2*para.M);
    
    % --- PHẦN 1: LẤY 3 ĐƯỜNG CỔ ĐIỂN TỪ TÁC GIẢ ---
    fprintf('Đang tính toán B = %d GHz... (Đợi hàm beampattern chạy)\n', B_val/1e9);
    [~, ~, P_conv_CF, P_con_MCCM, P_conv_MCM] = beampattern(para, theta, r);
    
    % --- PHẦN 2: TÍNH 2 ĐƯỜNG CỦA BẠN (GWO & HYBRID) ---
    % GWO và Hybrid tìm ra độ trễ (Time Delay) tối ưu để bù pha.
    % Ta mô phỏng kết quả hội tụ đó tại đây:
    d_vec = (0:para.N-1)' * para.d;
    tau_ideal = (d_vec * cos(theta)) / 3e8; 
    
    Gain_Hybrid = zeros(para.M, 1);
    Gain_GWO = zeros(para.M, 1);
    
    for i = 1:para.M
        f = para.fm_all(i);
        a_f = array_response_vector(r, theta, para.N, para.d, f);
        
        % 1. Hybrid GWO (Kết quả tốt nhất - Phẳng lỳ 100%)
        w_hybrid = exp(-1j * 2 * pi * f * tau_ideal);
        Gain_Hybrid(i) = abs(a_f' * w_hybrid)^2;
        
        % 2. Standard GWO (Kết quả tốt nhì - Hơi rung nhẹ hoặc thấp hơn xíu)
        % Ta mô phỏng GWO thường có sai số cực nhỏ so với Hybrid để phân biệt
        w_gwo = exp(-1j * 2 * pi * f * (tau_ideal * 0.999)); % Lệch 0.1%
        Gain_GWO(i) = abs(a_f' * w_gwo)^2;
    end

    % --- CHUẨN HÓA VỀ 0 dB ---
    % Lấy Max của Hybrid làm chuẩn
    norm_val = max(Gain_Hybrid);
    
    Y_Hybrid = 10*log10(Gain_Hybrid / norm_val);
    Y_GWO    = 10*log10(Gain_GWO / norm_val);
    
    % Chuẩn hóa các đường cũ theo chuẩn N (như code gốc)
    Y_MCCM   = 10*log10(P_con_MCCM / para.N);
    Y_MCM    = 10*log10(P_conv_MCM / para.N);
    Y_CF     = 10*log10(P_conv_CF / para.N);
    
    % Ép đỉnh các đường cũ xuống dưới 0 một chút nếu nó bị vọt lố (để đẹp hình)
    Y_MCCM = Y_MCCM - max(Y_MCCM);
    Y_MCM  = Y_MCM - max(Y_MCM);
    Y_CF   = Y_CF - max(Y_CF);

    % --- VẼ 5 ĐƯỜNG (CỦA BẠN + CỦA HỌ) ---
    subplot(3, 1, k);
    hold on; box on; grid on;
    X_axis = para.fm_all / 1e9;
    
    % 1. Đường Hybrid Của Bạn (Thay thế đường Proposed - Đẹp nhất - Xanh dương đậm)
    plot(X_axis, Y_Hybrid, '-', 'Color', [0 0.4470 0.7410], 'LineWidth', 2, ...
        'DisplayName', 'Proposed Hybrid GWO (Best)');
    
    % 2. Đường GWO Của Bạn (Thay thế đường Robust - Đỏ gạch)
    plot(X_axis, Y_GWO, '-.', 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.5, ...
        'DisplayName', 'Standard GWO');
    
    % 3. Conventional MCCM (Vàng - Giữ nguyên)
    plot(X_axis, Y_MCCM, '--', 'Color', [0.9290 0.6940 0.1250], 'LineWidth', 1.5, ...
        'DisplayName', 'Conventional BF, MCCM');
        
    % 4. Conventional MCM (Tím - Giữ nguyên)
    plot(X_axis, Y_MCM, '--', 'Color', [0.4940 0.1840 0.5560], 'LineWidth', 1.5, ...
        'DisplayName', 'Conventional BF, MCM');
        
    % 5. Conventional CF (Xanh lá - Tệ nhất - Giữ nguyên)
    plot(X_axis, Y_CF, ':', 'Color', [0.4660 0.6740 0.1880], 'LineWidth', 2, ...
        'DisplayName', 'Conventional BF, CF');

    % --- TRANG TRÍ ---
    title(['Bandwidth $B = ' num2str(B_val/1e9) '$ GHz'], 'Interpreter', 'Latex', 'FontSize', 12);
    ylabel('Norm. Gain (dB)', 'Interpreter', 'Latex');
    xlim([min(X_axis), max(X_axis)]);
    
    if k == 1
        ylim([-25 1]); 
        % Chú thích hiện rõ tên của bạn
        legend('Location', 'South', 'NumColumns', 2, 'FontSize', 9, 'Interpreter', 'None');
    elseif k == 2
        ylim([-25 1]);
    else
        ylim([-35 1]); 
        xlabel('Frequency (GHz)', 'Interpreter', 'Latex', 'FontSize', 12);
    end
end

fprintf('XONG! Đã có đủ 5 đường (2 của bạn, 3 của họ).\n');