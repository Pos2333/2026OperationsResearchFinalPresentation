# SOCP例题

## 给出问题

**例.**输电系统电压$V=500kV$，一条输电线传输有功功率 $P$ 和无功功率 $Q$。线路要求电流不超过$I_{max}=1000A$。
$$
max\, 收益=0.5P+0.3Q\\
s.t.\begin{cases}
\sqrt{P^2+Q^2}\leq V\cdot I_{max}\\
200\leq P \leq 400 \, MW\\
0 \leq Q \leq 300 \, MVar
\end{cases}
$$

## 问题建模

注意到$\sqrt{P^2+Q^2}\leq V\cdot I_{max}$，若直接强制转化为LP会过于保守或精度不足。

将其转化为二阶锥约束$∥Ax+b∥_2≤c^Tx+d$，新问题转化为SOCP，如下：
$$
max\, 收益=0.5P+0.3Q\\
s.t.\begin{cases}
∥(P,Q)∥_2 \leq 500\\
200\leq P \leq 400\\
0 \leq Q \leq 300
\end{cases}
$$
确认为凸优化，可以求解。

## 问题求解

<img src="E:\LambCot_local\.PP3_天津大学\01课程\20260115运筹学大作业\SOCP\socp.png" alt="socp" style="zoom: 33%;" />

- 线性部分可行域（矩形）与锥约束可行域（圆锥）结合
- 最优点沿收益增长方向（右上）移动，直到可行域边界
- 可能的最优点在：
  1. **锥边界**：圆与矩形右上角的交点
  2. **矩形顶点**：(400,300) 但可能超出圆半径
- 检查点 (400,300)：
  长度 = $\sqrt{400^2+300^2}$**正好在圆上**
  收益 = 0.5×400 + 0.3×300 = 290（最大）
- 最优解：$P^*$=400 $Q^*$=300
  最大收益：290万元
  **恰好同时触及所有约束边界**

## 代码复现

> 这一部分不放在ppt上，附github链接和整理后的结果即可。

使用MATLAB的`CVX`工具箱进行求解。

> CVX是一个专门用来求解凸优化问题的求解器工具箱，包括SDPT3、SeDuMi、Gurobi等。从它的logo也能一眼看出来它是干这个的。

<img src="E:\LambCot_local\.PP3_天津大学\01课程\20260115运筹学大作业\SOCP\CVX.png" alt="CVX" style="zoom:50%;" />

<img src="E:\LambCot_local\.PP3_天津大学\01课程\20260115运筹学大作业\SOCP\CVX_title.png" alt="CVX_title" style="zoom:50%;" />

```matlab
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
```

同时我们也编写另一段代码可视化求解过程（结果图片见上）。

```matlab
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
```

---

原始结果如下：

``` MATLAB
>> socp_solve
 
Calling SeDuMi 1.02,: 8 variables, 3 equality constraints
   For improved efficiency, SeDuMi is solving the dual problem.
------------------------------------------------------------
SeDuMi 1.3.7 by AdvOL, 2005-2008 and Jos F. Sturm, 1998-2003.
Alg = 2: xz-corrector, Adaptive Step-Differentiation, theta = 0.250, beta = 0.500
eqs m = 3, order n = 8, dim = 9, blocks = 2
nnz(A) = 8 + 0, nnz(ADA) = 9, nnz(L) = 6
 it :     b*y       gap    delta  rate   t/tP*  t/tD*   feas cg cg  prec
  0 :            1.09E+03 0.000
  1 :   6.88E+01 3.93E+02 0.000 0.3594 0.9000 0.9000   2.04  1  1  1.2E+00
  2 :   1.29E+02 1.11E+02 0.000 0.2826 0.9000 0.9000   1.63  1  1  3.6E-01
  3 :   1.88E+02 5.18E+00 0.000 0.0466 0.9900 0.9900   1.02  1  1  1.8E-02
  4 :   1.90E+02 3.05E-03 0.000 0.0006 0.9999 0.9999   1.00  1  1  1.1E-05
  5 :   1.90E+02 7.90E-05 0.085 0.0259 0.9900 0.9900   1.00  1  1  2.8E-07
  6 :   1.90E+02 2.27E-07 0.000 0.0029 0.9990 0.9990   1.00  1  1  8.5E-10
  7 :   1.90E+02 1.62E-08 0.364 0.0715 0.9900 0.9900   1.01  1  1  6.1E-11
  8 :   1.90E+02 2.90E-09 0.000 0.1787 0.9000 0.9079   1.01  1  1  1.1E-11
  9 :   1.90E+02 5.15E-11 0.000 0.0178 0.9901 0.9900   1.00  1  1  1.9E-13

iter seconds digits       c*x               b*y
  9      0.0  12.6  1.9000000000e+02  1.9000000000e+02
|Ax-b| =   1.7e-14, [Ay-c]_+ =   0.0E+00, |x|=  5.1e-01, |y|=  3.6e+02

Detailed timing (sec)
   Pre          IPM          Post
1.501E-02    4.000E-02    1.992E-03    
Max-norms: ||b||=5.000000e-01, ||c|| = 500,
Cholesky |add|=0, |skip| = 0, ||L.L|| = 1.
------------------------------------------------------------
Status: Solved
Optimal value (cvx_optval): +290
 
最优有功功率 P = 400.00 MW
最优无功功率 Q = 300.00 MVar
最大收益 = 290.00 万元
视在功率 S = 500.00 MVA
>> 
```

求解结果与人工计算相符。

## 总结

由以上问题，可以直观体现出SOCP具有以下优势：

- 相比非线性规划：SOCP是凸问题，保证找到全局最优解
- 相比线性近似：SOCP更精确，不损失精度
- 计算效率：有专门的内点法，可高效求解大规模问题

