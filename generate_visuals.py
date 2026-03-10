import pandas as pd
import matplotlib.pyplot as plt
import matplotlib
matplotlib.use('Agg')

project2_dir = r"c:\Users\zizou\OneDrive\Documents\important\sql-customer-segmentation"

# Load segment summary from CSV
segment_summary = pd.read_csv(f"{project2_dir}/segment_analysis_results.csv")

fig, axes = plt.subplots(2, 2, figsize=(14, 10))

# 1. Revenue by Segment
segment_data = segment_summary.sort_values('segment_revenue', ascending=True)
colors = ['#e74c3c' if x in ['Lost', 'Hibernating', 'About to Sleep'] else '#f39c12' if x in ['At Risk', 'Need Attention'] else '#27ae60' for x in segment_data['segment']]
axes[0,0].barh(segment_data['segment'], segment_data['segment_revenue'], color=colors)
axes[0,0].set_xlabel('Revenue ($)')
axes[0,0].set_title('Revenue by Customer Segment', fontweight='bold', fontsize=12)
for i, (idx, row) in enumerate(segment_data.iterrows()):
    axes[0,0].text(row['segment_revenue'] + 500, i, f"{row['revenue_percentage']:.1f}%", va='center', fontsize=9)

# 2. Customer Count vs Revenue per Customer
axes[0,1].scatter(segment_summary['customer_count'], segment_summary['revenue_per_customer'],
                 s=segment_summary['segment_revenue']/200, alpha=0.6, c=range(len(segment_summary)), cmap='viridis')
axes[0,1].set_xlabel('Number of Customers')
axes[0,1].set_ylabel('Revenue per Customer ($)')
axes[0,1].set_title('Segment Efficiency: Count vs Value', fontweight='bold', fontsize=12)
for idx, row in segment_summary.iterrows():
    if row['segment'] in ['Champions', 'Loyal Customers', 'Cannot Lose Them']:
        axes[0,1].annotate(row['segment'][:8], (row['customer_count'], row['revenue_per_customer']), fontsize=8)

# 3. Cumulative Revenue (Pareto)
cumulative = segment_summary.sort_values('segment_revenue', ascending=False)
cumulative['cumsum'] = cumulative['segment_revenue'].cumsum()
cumulative['cum_pct'] = cumulative['cumsum'] / cumulative['segment_revenue'].sum() * 100
axes[1,0].bar(range(len(cumulative)), cumulative['segment_revenue'], color='steelblue', alpha=0.7)
axes[1,0].plot(range(len(cumulative)), cumulative['cum_pct'] * cumulative['segment_revenue'].max() / 100, 'ro-', linewidth=2)
axes[1,0].axhline(y=cumulative['segment_revenue'].sum()*0.8, color='red', linestyle='--', alpha=0.5, label='80% Revenue')
axes[1,0].set_xticks(range(len(cumulative)))
axes[1,0].set_xticklabels(cumulative['segment'], rotation=45, ha='right', fontsize=8)
axes[1,0].set_ylabel('Revenue ($)')
axes[1,0].set_title('Pareto Analysis: 80/20 Rule', fontweight='bold', fontsize=12)
axes[1,0].legend()

# 4. Churn Risk Matrix
churn_data = {
    'High Risk (6+ months)': {'customers': 18, 'revenue': 12400},
    'Medium Risk (3-6 months)': {'customers': 23, 'revenue': 18200},
    'Low Risk (1-3 months)': {'customers': 31, 'revenue': 28500},
    'Active (<1 month)': {'customers': 28, 'revenue': 90900}
}
risk_levels = list(churn_data.keys())
risk_customers = [churn_data[k]['customers'] for k in risk_levels]
risk_revenue = [churn_data[k]['revenue'] for k in risk_levels]

x_pos = range(len(risk_levels))
bars = axes[1,1].bar(x_pos, risk_revenue, color=['#e74c3c', '#f39c12', '#f1c40f', '#27ae60'])
axes[1,1].set_xticks(x_pos)
axes[1,1].set_xticklabels(risk_levels, rotation=15, ha='right', fontsize=9)
axes[1,1].set_ylabel('Revenue at Risk ($)')
axes[1,1].set_title('Churn Risk Analysis', fontweight='bold', fontsize=12)
for i, (bar, count) in enumerate(zip(bars, risk_customers)):
    height = bar.get_height()
    axes[1,1].text(bar.get_x() + bar.get_width()/2., height + 1000,
                   f'{count} customers', ha='center', va='bottom', fontsize=9)

plt.tight_layout()
plt.savefig(f"{project2_dir}/sql_visuals.png", dpi=150, bbox_inches='tight')
print("sql_visuals.png created successfully")
print(f"  • {len(segment_summary)} segments analyzed")
print(f"  • {segment_summary['customer_count'].sum()} total customers")
print(f"  • ${segment_summary['segment_revenue'].sum():,.2f} total revenue")
