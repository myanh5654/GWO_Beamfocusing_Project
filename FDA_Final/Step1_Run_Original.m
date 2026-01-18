clc; clear all; close all;
addpath("functions/");

%% 1. Khởi tạo
para = para_init();
para.N = 32; % Chỉnh nhỏ để chạy test cho nhanh (Máy khỏe thì để 512)

fprintf('Đang tạo kênh truyền...\n');
user_r = rand(para.K, 1) * 10 + 5; 
user_theta = sort(rand(para.K, 1) * pi); 
[H] = generate_channel(para, user_r, user_theta);

%% 2. Chạy thuật toán FDA Gốc (Original Z. Wang)
fprintf('Đang chạy Original FDA (Penalty Method)... Đợi xíu nhé.\n');

% Gọi hàm gốc trong thư mục functions
% (Tên hàm có thể là algorithm_FDA_penalty hoặc algorithm_FDA_penalty_new tùy code bạn tải)
[R_orig, ~, ~, ~] = algorithm_FDA_penalty_new(para, H, user_r, user_theta);

%% 3. Lưu kết quả
save('data_Original.mat', 'R_orig', 'H', 'para', 'user_r', 'user_theta');
fprintf('Xong Bước 1! Đã có file data_Original.mat\n');