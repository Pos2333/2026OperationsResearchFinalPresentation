% SOCP求解：电网功率优化
cvx_solver sedumi
cvx_begin
    variables P Q
    maximize(0.5*P + 0.3*Q)
    subject to
        norm([P; Q]) <= 500
        200 <= P <= 400
        0 <= Q <= 300
cvx_end

% 输出结果
fprintf('最优有功功率 P = %.2f MW\n', P);
fprintf('最优无功功率 Q = %.2f MVar\n', Q);
fprintf('最大收益 = %.2f 万元\n', 0.5*P + 0.3*Q);
fprintf('视在功率 S = %.2f MVA\n', norm([P; Q]));

% 可视化SOCP约束
figure('Position', [100, 100, 800, 600]);

% 1. 绘制锥约束（圆）
theta = linspace(0, 2*pi, 100);
x_circle = 500 * cos(theta);
y_circle = 500 * sin(theta);
fill(x_circle, y_circle, [0.9, 0.95, 1], 'EdgeColor', 'b', 'LineWidth', 1.5);
hold on;

% 2. 绘制矩形约束
rectangle('Position', [200, 0, 200, 300], 'EdgeColor', 'r', 'LineWidth', 1.5, 'LineStyle', '--');

% 3. 标注最优解
plot(P, Q, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
text(P+10, Q+10, sprintf('最优解\n(%.0f, %.0f)', P, Q), 'FontSize', 10);

% 4. 绘制目标函数等高线
[P_grid, Q_grid] = meshgrid(150:50:450, -100:50:400);
profit = 0.5*P_grid + 0.3*Q_grid;
contour(P_grid, Q_grid, profit, 15, 'LineWidth', 0.5, 'LineColor', [0.5, 0.5, 0.5]);

% 5. 标记可行域
fill([200, 400, 400, 200], [0, 0, 300, 300], [1, 0.9, 0.9], 'FaceAlpha', 0.3);

% 6. 图形标注
xlabel('有功功率 P (MW)', 'FontSize', 12);
ylabel('无功功率 Q (MVar)', 'FontSize', 12);
title('SOCP问题可视化：锥约束（圆）与矩形约束的交集', 'FontSize', 14);
legend('锥约束 S≤500', '功率上下限', '最优解', '收益等高线', '可行域', 'Location', 'best');
grid on;
axis equal;
xlim([0, 550]);
ylim([-50, 350]);