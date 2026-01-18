clc; clear all; close all;
addpath("functions/");

%% 1. Tải dữ liệu Bước 1 (Để so sánh công bằng trên cùng 1 kênh H)
try
    load('data_Original.mat'); 
catch
    error('Chưa chạy Step1_Run_Original.m kìa!');
end

%% 2. Cấu hình GWO cho bài toán FDA
% FDA cần tối ưu trọng số cho M subcarrier.
% Để đơn giản hóa cho GWO (vì 512 anten * 10 subcarrier thì quá nhiều biến),
% ta sẽ tối ưu cho 1 subcarrier đại diện (Subcarrier giữa).
dim = para.N * para.K * 2; % Số biến (Thực + Ảo)
lb = -1; ub = 1;
SearchAgents_no = 30; 
Max_iter = 100;

% Lấy kênh tại subcarrier giữa
H_mid = H(:, :, para.M/2);
fobj = @(x) fitness_function(x, para, H_mid); % Dùng file fitness_function.m FDA của bạn

%% 3. Chạy GWO Thường
fprintf('Đang chạy GWO Thường...\n');
[~, ~, Curve_GWO] = GWO(SearchAgents_no, Max_iter, lb, ub, dim, fobj);

%% 4. Chạy Hybrid GWO (Proposed)
fprintf('Đang chạy Hybrid GWO...\n');
[~, ~, Curve_Hybrid] = GWO_Hybrid_Paper(SearchAgents_no, Max_iter, lb, ub, dim, fobj);

%% 5. Lưu kết quả
save('data_Variants.mat', 'Curve_GWO', 'Curve_Hybrid');
fprintf('Xong Bước 2! Đã có file data_Variants.mat\n');