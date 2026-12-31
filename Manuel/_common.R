# _common.R — chargé au début de chaque chapitre (aucun code n'est affiché)
options(OutDec = ",")
suppressPackageStartupMessages({ library(ggplot2); library(quantreg) })
knitr::opts_chunk$set(dev = if (requireNamespace("ragg", quietly = TRUE)) "ragg_png" else "png", dpi = 200, fig.align = "center", out.width = "85%")

# Nombres dans le texte : virgule décimale, vrai signe moins
f  <- function(x, d = 2) { x <- round(x, d); x[x == 0] <- 0; out <- formatC(x, format = "f", digits = d, decimal.mark = ","); sub("^-", "−", out) }
fs <- function(x, d = 2) ifelse(x > 0, paste0("+", f(x, d)), f(x, d))
pct <- function(x, d = 1) paste0(f(100 * x, d), " %")
# Nombres à l'intérieur des formules $...$ : virgule {,}
fm <- function(x, d = 2) { x <- round(x, d); x[x == 0] <- 0; gsub(",", "{,}", formatC(x, format = "f", digits = d, decimal.mark = ","), fixed = TRUE) }

theme_set(theme_minimal(base_size = 14) + theme(legend.position = "bottom", panel.grid.minor = element_blank()))
bleu <- "#1d5a8c"; orange <- "#b85b27"; vert <- "#087667"; gris <- "grey45"; rouge <- "#b03a2e"; violet <- "#6148a1"

APP <- "https://shiny.dcstats.org/QuantReg/"

# Moteur de l'application : les nombres du manuel sont ceux que l'application
# affiche avec les mêmes réglages et la même graine.
rq_env <- new.env()
suppressPackageStartupMessages(sys.source("outils/regquantile_global.R", envir = rq_env, keep.source = FALSE))
for (nm in c("simuler", "ajuster", "predire", "quantile_vrai", "moyenne_vraie", "densite_vraie", "coef_vrai",
             "processus", "pseudo_R1", "perte", "croisement", "graphique", "qnom", "palette_q", "taus"))
  assign(nm, get(nm, envir = rq_env))
N <- 240; GR <- 42; X12 <- c(3, 8)
# Valeur d'un quantile ajusté à des durées données.
qaj <- function(scen, tau, x, forme = "droite", n = N, graine = GR, point = TRUE) {
  m <- ajuster(simuler(scen, n, graine, point), forme, tau)
  as.numeric(predict(m$quantiles[[1]], data.frame(z = x - 5)))
}
mco <- function(scen, x, forme = "droite", n = N, graine = GR, point = TRUE) {
  m <- ajuster(simuler(scen, n, graine, point), forme, .5)
  as.numeric(predict(m$moyenne, data.frame(z = x - 5)))
}
