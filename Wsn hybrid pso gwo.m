%  Hybrid PSO-GWO (Particle Swarm Optimization + Grey Wolf Optimization)
%  for optimal Cluster Head (CH) selection / placement.
%
%  Department of Electronics and Communication Engineering
%  Nalla Narasimha Reddy Group of Institutions
%
%  Authors : Gunji Hemanth (237Z1A0468)
%            Chintha Charan Sai (237Z1A0436)
%            Chatakolla Abyudai (237Z1A0428)
%  Guide   : Mr. P.K. Kulkarni, Associate Professor
clear; clc; close all;
rng(1);   % fixed seed for reproducibility (remove/change for random runs)

%% ---------------------- Network / Problem Parameters -------------------
numNodes   = 50;     % number of sensor nodes
numCH      = 3;       % number of cluster heads to optimize
areaSize   = 100;     % network deployed in [0, areaSize] x [0, areaSize]
maxIter    = 50;       % maximum iterations
popSize    = 20;       % number of search agents (particles / wolves)

dim        = numCH * 2;             % each CH has (x, y) -> dimension of search space
lb         = zeros(1, dim);         % lower bound
ub         = areaSize * ones(1, dim); % upper bound

%% ---------------------- Initialization ---------------------------------
% Random sensor node positions
nodes = areaSize * rand(numNodes, 2);

% Random initial population (candidate CH position sets)
positions = lb + (ub - lb) .* rand(popSize, dim);

% PSO velocity initialization
velocities = zeros(popSize, dim);
w      = 0.7;    % inertia weight
c1     = 1.5;    % cognitive coefficient
c2     = 1.5;    % social coefficient

% Personal best (for PSO component)
pBest       = positions;
pBestScore  = inf(popSize, 1);

% Global best / GWO leaders (alpha, beta, delta)
alphaPos = zeros(1, dim); alphaScore = inf;
betaPos  = zeros(1, dim); betaScore  = inf;
deltaPos = zeros(1, dim); deltaScore = inf;

convergenceCurve = zeros(1, maxIter);

%% ---------------------- Fitness Function --------------------------------
% Fitness = total distance from every sensor node to its nearest CH
% (lower is better -> minimizes intra-cluster communication energy)
fitnessFunc = @(chSet) computeFitness(chSet, nodes, numCH);

% Evaluate initial population
for i = 1:popSize
    pBestScore(i) = fitnessFunc(positions(i, :));
end

%% ---------------------- Main Optimization Loop --------------------------
for t = 1:maxIter

    % ---- Evaluate fitness & update leaders (GWO alpha/beta/delta) ----
    for i = 1:popSize
        fitness = fitnessFunc(positions(i, :));

        % Update personal best (PSO)
        if fitness < pBestScore(i)
            pBestScore(i) = fitness;
            pBest(i, :)   = positions(i, :);
        end

        % Update GWO leaders
        if fitness < alphaScore
            deltaScore = betaScore;  deltaPos = betaPos;
            betaScore  = alphaScore; betaPos  = alphaPos;
            alphaScore = fitness;    alphaPos = positions(i, :);
        elseif fitness < betaScore
            deltaScore = betaScore;  deltaPos = betaPos;
            betaScore  = fitness;    betaPos  = positions(i, :);
        elseif fitness < deltaScore
            deltaScore = fitness;    deltaPos = positions(i, :);
        end
    end

    a = 2 - t * (2 / maxIter);   % GWO control parameter, linearly decreases 2 -> 0

    for i = 1:popSize
        % ---------------- PSO Update ----------------
        r1 = rand(1, dim); r2 = rand(1, dim);
        velocities(i, :) = w * velocities(i, :) ...
            + c1 * r1 .* (pBest(i, :) - positions(i, :)) ...
            + c2 * r2 .* (alphaPos - positions(i, :));
        psoPos = positions(i, :) + velocities(i, :);

        % ---------------- GWO Update ----------------
        A1 = 2 * a * rand(1, dim) - a; C1 = 2 * rand(1, dim);
        D_alpha = abs(C1 .* alphaPos - positions(i, :));
        X1 = alphaPos - A1 .* D_alpha;

        A2 = 2 * a * rand(1, dim) - a; C2 = 2 * rand(1, dim);
        D_beta = abs(C2 .* betaPos - positions(i, :));
        X2 = betaPos - A2 .* D_beta;

        A3 = 2 * a * rand(1, dim) - a; C3 = 2 * rand(1, dim);
        D_delta = abs(C3 .* deltaPos - positions(i, :));
        X3 = deltaPos - A3 .* D_delta;

        gwoPos = (X1 + X2 + X3) / 3;

        % ---------------- Hybrid Update (combine PSO & GWO) ----------------
        positions(i, :) = 0.5 * psoPos + 0.5 * gwoPos;

        % ---------------- Boundary Check ----------------
        positions(i, :) = max(min(positions(i, :), ub), lb);
    end

    convergenceCurve(t) = alphaScore;
    fprintf('Iteration %d   Best Fitness = %.4f\n', t, alphaScore);
end

%% ---------------------- Results -----------------------------------------
bestCH = reshape(alphaPos, 2, numCH)';   % numCH x 2 matrix of (x, y)

fprintf('\nOptimized Cluster Head Positions (Hybrid PSO-GWO):\n');
disp(bestCH);

%% ---------------------- Assign nodes to nearest CH -----------------------
assign = zeros(numNodes, 1);
for i = 1:numNodes
    d = sqrt(sum((bestCH - nodes(i, :)).^2, 2));
    [~, assign(i)] = min(d);
end

%% ---------------------- Plot: Network Clustering -------------------------
figure('Name', 'WSN Clustering using Hybrid PSO-GWO');
colors = lines(numCH);
hold on;
for i = 1:numNodes
    plot(nodes(i,1), nodes(i,2), '.', 'Color', colors(assign(i),:), 'MarkerSize', 14);
    plot([nodes(i,1) bestCH(assign(i),1)], [nodes(i,2) bestCH(assign(i),2)], ...
        '--', 'Color', [0.5 0.5 0.5]);
end
plot(bestCH(:,1), bestCH(:,2), 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
legend('Sensor Nodes', 'Cluster Heads', 'Location', 'best');
title('WSN Clustering using Hybrid PSO-GWO');
xlabel('X-axis'); ylabel('Y-axis');
xlim([0 areaSize]); ylim([0 areaSize]); grid on; box on;

%% ---------------------- Plot: Convergence Curve ---------------------------
figure('Name', 'Convergence Curve (Hybrid PSO-GWO)');
plot(1:maxIter, convergenceCurve, 'b-', 'LineWidth', 1.5);
title('Convergence Curve (Hybrid PSO-GWO)');
xlabel('Iteration'); ylabel('Best Fitness'); grid on;

function fitness = computeFitness(chSet, nodes, numCH)
% COMPUTEFITNESS  Sum of distances from each node to its nearest CH.
%   chSet : 1 x (2*numCH) vector encoding CH (x,y) pairs
%   nodes : numNodes x 2 matrix of sensor node coordinates
%   numCH : number of cluster heads

    CH = reshape(chSet, 2, numCH)';   % numCH x 2
    numNodes = size(nodes, 1);
    total = 0;
    for i = 1:numNodes
        d = sqrt(sum((CH - nodes(i, :)).^2, 2));
        total = total + min(d);
    end
    fitness = total;
end
