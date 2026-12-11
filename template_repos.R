

library(gh)

repos_to_create <- c("SS3", "SAM", "FLSAM", "Spict", "SMS", "Category3", "Category5", "SAMfromSA", "SESAMfromSA")

results <- lapply(repos_to_create, function(r) {
  try({
  gh(
    "POST /orgs/{org}/repos", org = "ices-tools-dev",
    name        = paste0(r, "_taf_template"),
    description = paste0("TAF template for the ", r, " method."),
    private     = FALSE,
    auto_init   = TRUE
  )}
  )
})
