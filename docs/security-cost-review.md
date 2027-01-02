## 7. Cost Optimization and Financial Governance

### Billing Review

Review date: January 2, 2027.

| Billing Metric | Actual Value |
|---|---|
| Review period | September 1, 2026 to January 2, 2027 |
| Gross AWS usage charges | Approximately $69.65 |
| Promotional credits applied | $69.66 |
| Net unblended cost | Approximately $0.00 |
| Remaining promotional credits | $130.34 |
| Credit expiration | September 21, 2027 |
| December gross usage | $58.17 |
| Forecasted monthly spending | Approximately $136-$138 |

### Monthly Gross Usage

| Month | Gross Cost |
|---|---:|
| September 2026 | $8.14 |
| October 2026 | $0.003 |
| November 2026 | $3.33 |
| December 2026 | $58.17 |

### Budget Governance

| Budget Name | Monthly Limit | Actual Utilization | Status |
|---|---:|---:|---|
| monthly-cost-guardrail | $50.00 | 0% | Forecasted to exceed |
| tc2-dev-cost-budget | $50.00 | 0% | Forecasted to exceed |
| zero-spend-alert | $1.00 | 0% | Forecasted to exceed |

### Financial Risk Assessment

Although the reported net AWS cost was approximately
zero, promotional credits offset underlying usage charges.

December gross usage reached $58.17, equivalent to
116.34% of a $50 monthly budget before credits.

All three budgets reported a forecasted threshold breach.

Reported zero net spending does not mean the
infrastructure has no operating cost.

EC2-Other also showed a small net charge of
approximately $0.08.

### Implemented Cost Controls

- Horizontal Pod Autoscaler.
- Cluster Autoscaler.
- Container CPU and memory requests and limits.
- Shared EKS infrastructure for Jenkins and GitOps.
- ECR image lifecycle policies.
- AWS Budgets and spending alerts.
- Cost Explorer monitoring.

### Cost Optimization Recommendations

- Evaluate infrastructure using gross usage charges,
  rather than relying exclusively on promotional credits.
- Review NAT Gateway, EKS, EC2 and ALB costs.
- Right-size worker nodes based on observed utilization.
- Review monitoring workload resource consumption.
- Evaluate budget settings to track costs before credits.
- Decommission temporary infrastructure after validation.

### Billing Scope and Limitations

The billing figures represent the reviewed AWS account
usage across the selected period and are not exclusively
attributed to Tech Challenge 2.

Figures are rounded, and forecasted spending is an
estimate rather than a confirmed future charge.
