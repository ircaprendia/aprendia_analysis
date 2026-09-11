# ============================================================
# activation_chart_example.R
# Verify the activation / churn / reactivation chart end-to-end.
#
# Run 04_prep_dashboard_data.R first to generate agg_activation.rds,
# or uncomment the source() line below to run it inline.
# ============================================================

source("scripts/04_prep_dashboard_data.R")

source("config/nigeria_pilot.R")
source("functions/dash_visualisations.R")

agg_activation <- readRDS("data/nigeria/agg_activation.rds")

glimpse(agg_activation)

plot_dash_activation(agg_activation)
