# Hybridization of Clustering in Wireless Sensor Networks

**Hybrid PSO–GWO** (Particle Swarm Optimization + Grey Wolf Optimization) for energy-efficient Cluster Head (CH) selection in Wireless Sensor Networks (WSNs).

> Mini Project — Department of Electronics and Communication Engineering
> Nalla Narasimha Reddy Group of Institutions (NNRG), School of Engineering

---

## Overview

Wireless Sensor Networks consist of battery-powered nodes that must sense and relay data to a Base Station (BS) as efficiently as possible. **Clustering** reduces energy consumption by grouping nodes and electing a **Cluster Head (CH)** per group to aggregate and forward data.

This project reviews existing clustering optimization techniques (GA, PSO, ACO, ABC, Firefly, GWO, Q-learning, etc.) and proposes a **Hybrid PSO-GWO algorithm** that combines:

- **PSO's** fast convergence via velocity-based exploration, and
- **GWO's** leadership-based exploitation (alpha, beta, delta wolves)

to obtain near-optimal Cluster Head positions that minimize intra-cluster communication distance and balance energy usage across the network.

---

##  Team

| Name | Roll No. |
|---|---|
| Gunji Hemanth | 237Z1A0468 |
| Chintha Charan Sai | 237Z1A0436 |
| Chatakolla Abyudai | 237Z1A0428 |

**Guide:** Mr. P.K. Kulkarni, Associate Professor

---

## Repository Structure

```
wsn-hybrid-pso-gwo/
├── src/
│   └── wsn_hybrid_pso_gwo.m   # MATLAB implementation of the Hybrid PSO-GWO algorithm
├── results/                    # Generated plots / output logs (created after running)
├── docs/
│   └── literature_survey.md   # Summary of related hybrid optimization work
├── README.md
├── LICENSE
└── .gitignore
```

---

##  Algorithm

```
Start
 └─ Initialize random sensor nodes + random CH positions
 └─ Evaluate fitness (distance of each node to nearest CH)
 └─ Loop (until Iteration == MaxIter):
      ├─ PSO Update      → velocity update, move towards personal/global best
      ├─ GWO Update      → position update guided by Alpha, Beta, Delta wolves
      ├─ Hybrid Update   → combine PSO & GWO candidate positions
      └─ Boundary Check  → clip CH positions to the deployment area
 └─ End → Output: Optimized CH positions + Best Fitness Value
```

**Fitness function:** total distance from every sensor node to its nearest Cluster Head (lower = better, i.e., lower intra-cluster transmission energy).

---

### Adjustable Parameters (top of script)
| Parameter | Description | Default |
|---|---|---|
| `numNodes` | Number of sensor nodes | 50 |
| `numCH` | Number of cluster heads | 3 |
| `areaSize` | Deployment area (square) | 100 |
| `maxIter` | Maximum iterations | 50 |
| `popSize` | Number of search agents | 20 |

---

## Sample Output

```
Iteration 48   Best Fitness = 522.0009
Iteration 49   Best Fitness = 522.0459
Iteration 50   Best Fitness = 522.0112

Optimized Cluster Head Positions (Hybrid PSO-GWO):
   74.8139   61.0073
   29.0274   76.4548
   44.3315   17.0075
```

### Comparison with Existing Hybrid Methods

| Method | Fitness Value | Iterations | Convergence Speed | Performance |
|---|---|---|---|---|
| GA + PSO | 560+ | 60 | Slow | Good |
| PSO + GA LEACH | 548+ | 60 | Slow | Good |
| ACO + ABC | 540+ | 55 | Medium | Better |
| ABC + Firefly | 535+ | 55 | Medium | Better |
| Q-learning + ABC | 524+ | 52 | Fast | Excellent |
| Grey Wolf + Whale | 523+ | 51 | Very Fast | Excellent |
| **Hybrid PSO-GWO (Proposed)** | **522.0112** | **50** | **Fastest** | **Best** |



## Advantages
- Improved energy efficiency via optimized CH placement
- Extended network lifetime through balanced CH rotation
- Scales well to a larger number of sensor nodes
- Reduced communication overhead via data aggregation at CHs
- Balanced energy load across nodes and cluster heads

## Disadvantages / Limitations
- Added computational complexity from running metaheuristic optimization
- Extra control-message overhead for cluster formation/maintenance
- Cluster heads can become a processing/communication bottleneck
- Frequent re-clustering can offset energy savings
- Convergence still requires multiple iterations

---

## Problem Statements Addressed
1. Limited battery power in sensor nodes
2. Inefficient Cluster Head selection in traditional protocols
3. High communication overhead between nodes, CHs, and the BS
4. Short overall network lifetime due to unbalanced load distribution

See [`docs/literature_survey.md`](docs/literature_survey.md) for the full survey of related hybrid optimization approaches and identified research gaps.


## License
This project is licensed under the [MIT License](LICENSE).
