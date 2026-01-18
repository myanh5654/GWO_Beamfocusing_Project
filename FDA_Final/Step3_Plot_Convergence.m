clc; clear all; close all;

%% 1. Tải dữ liệu
load('data_Original.mat');  % Chứa R_orig, para
load('data_Variants.mat');  % Chứa Curve_GWO, Curve_Hybrid

%% 2. Xử lý số liệu cho khớp
% R_orig là Sum Rate của M subcarriers.
% Curve_GWO là Cost (-Rate) của 1 subcarrier.

% Đổi dấu (Min -> Max) và nhân với M để ước lượng tổng Rate
Rate_GWO = -Curve_GWO * para.M;
Rate_Hybrid = -Curve_Hybrid * para.M;

% Cắt ngắn nếu dài quá để vẽ cho đẹp
len = min([length(R_orig), length(Rate_GWO)]);
iters = 1:len;

%% 3. Vẽ hình (Chuẩn Style báo cáo)
figure;
hold on; box on; grid on;

% Đường 1: Gốc (Màu đen nét đứt)
plot(R_orig(1:len), '--k', 'LineWidth', 2, 'DisplayName', 'Original FDA (Z. Wang)');

% Đường 2: GWO Thường (Màu xanh)
plot(Rate_GWO(1:len), '-b', 'LineWidth', 1.5, 'DisplayName', 'Standard GWO');

% Đường 3: Hybrid GWO (Màu đỏ - Đề xuất)
plot(Rate_Hybrid(1:len), '-r', 'LineWidth', 2, 'DisplayName', 'Proposed Hybrid GWO');

xlabel('Iterations');
ylabel('Spectral Efficiency (Sum Rate)');
title(['Convergence Comparison (N = ' num2str(para.N) ')']);
legend('Location', 'SouthEast');

hold off;