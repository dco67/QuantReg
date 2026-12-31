library(shiny)
library(ggplot2)
library(quantreg)

# -------------------------------------------------------------------------
# Régression quantile — 2026
# Daniel Coulombe, Ph.D.
# Lire le centre, la dispersion et les queues d'une distribution
# conditionnelle : missions guidées, distributions conditionnelles,
# processus quantile, perte quantile et diagnostic.
# -------------------------------------------------------------------------

taus <- c(.05, .1, .25, .5, .75, .9, .95)
qnom <- function(tau) paste0("Q", round(100 * tau))
palette_q <- setNames(c("#803447", "#bd512c", "#946618", "#087667", "#1f6394", "#6148a1", "#553654"), qnom(taus))
nom_termes <- c("(Intercept)" = "Constante (seuil à 5 h)", z = "X − 5 (pente à 5 h)", "I(z^2)" = "(X − 5)²")

# ---- Mise en forme ---------------------------------------------------------
fmt <- function(x, d = 2) {
  x <- round(as.numeric(x), d)
  x[!is.na(x) & x == 0] <- 0
  out <- formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = " ")
  out[is.na(x)] <- "—"
  sub("^-", "−", out)
}
fr <- fmt
fmt_sgn <- function(x, d = 2) ifelse(x > 0, paste0("+", fmt(x, d)), fmt(x, d))
# Tableau : colonnes numériques avec virgule décimale.
tab_fr <- function(df, d = 2) {
  for (j in seq_along(df)) if (is.numeric(df[[j]])) df[[j]] <- fmt(df[[j]], if (length(d) > 1) d[j] else d)
  df
}

# Virgule décimale pendant le dessin seulement (une option globale dérègle les curseurs).
renderPlot <- function(expr, ..., env = parent.frame(), quoted = FALSE) {
  if (!quoted) expr <- substitute(expr)
  expr <- bquote({
    .op <- options(OutDec = ",")
    tryCatch({
      .res <- .(expr)
      if (inherits(.res, "ggplot")) print(.res)
      invisible(NULL)
    }, finally = options(.op))
  })
  shiny::renderPlot(expr, ..., env = env, quoted = TRUE)
}

theme_atelier <- function(base = 18) {
  theme_minimal(base_size = base) +
    theme(panel.grid.minor = element_blank(), legend.position = "bottom",
          legend.box = "vertical", plot.margin = margin(10, 18, 10, 10),
          plot.title = element_text(face = "bold", size = base + 1),
          axis.title = element_text(face = "bold"))
}

# =========================================================================
# 1. Population simulée
# =========================================================================
# Score = forme(X) + bruit. Cinq scénarios :
#   parallele : bruit normal d'écart type 4, quantiles parallèles ;
#   eventail  : écart type 1 + 1,15 X, les quantiles s'écartent ;
#   asymetrie : bruit exponentiel décalé (médiane nulle), queue à droite ;
#   courbure  : forme quadratique qui plafonne, bruit d'écart type 4 ;
#   extreme   : comme parallele, avec un point ajouté à (10 ; 175).

forme_vraie <- function(x, scenario) {
  if (scenario == "courbure") 48 + 9 * x - .45 * x^2 else 48 + 2.4 * x
}
echelle <- function(x, scenario) {
  if (scenario == "eventail") 1 + 1.15 * x else 4
}

simuler <- function(scenario, n, graine, inclure_point = TRUE) {
  withr::with_seed(graine, {
    x <- seq(1, 10, length.out = n)
    bruit <- if (scenario == "asymetrie") 6 * (rexp(n) - log(2)) else echelle(x, scenario) * rnorm(n)
    d <- data.frame(x = x, y = forme_vraie(x, scenario) + bruit, point_extreme = FALSE)
    if (scenario == "extreme" && inclure_point)
      d <- rbind(d, data.frame(x = 10, y = 175, point_extreme = TRUE))
    d
  })
}

# Quantile de niveau tau de Y sachant X = x dans la population.
quantile_vrai <- function(x, tau, scenario) {
  decalage <- if (scenario == "asymetrie") 6 * (qexp(tau) - log(2)) else echelle(x, scenario) * qnorm(tau)
  forme_vraie(x, scenario) + decalage
}
moyenne_vraie <- function(x, scenario) {
  forme_vraie(x, scenario) + if (scenario == "asymetrie") 6 * (1 - log(2)) else 0
}
# Densité de Y sachant X = x.
densite_vraie <- function(y, x, scenario) {
  if (scenario == "asymetrie") {
    u <- (y - (forme_vraie(x, scenario) - 6 * log(2))) / 6
    ifelse(u >= 0, dexp(u) / 6, 0)
  } else dnorm(y, forme_vraie(x, scenario), echelle(x, scenario))
}

# Coefficients vrais du quantile tau, prédicteur centré z = X − 5.
coef_vrai <- function(tau, scenario, forme) {
  c0 <- if (scenario == "asymetrie") 6 * (qexp(tau) - log(2)) else qnorm(tau)
  out <- switch(scenario,
    eventail = c(60 + 6.75 * c0, 2.4 + 1.15 * c0, 0),
    courbure = c(81.75 + 4 * c0, 4.5, -0.45),
    asymetrie = c(60 + c0, 2.4, 0),
    c(60 + 4 * c0, 2.4, 0))
  if (forme == "droite") {
    # Pour la courbure, la « meilleure droite » n'a pas de valeur vraie simple.
    if (scenario == "courbure") return(c(NA, NA))
    out[1:2]
  } else out
}

# =========================================================================
# 2. Ajustement
# =========================================================================

formule_rq <- function(forme) if (forme == "droite") y ~ z else y ~ z + I(z^2)

ajuster <- function(d, forme, tau) {
  d$z <- d$x - 5
  f <- formule_rq(forme)
  list(quantiles = lapply(tau, function(q) suppressWarnings(rq(f, tau = q, data = d))),
       moyenne = lm(f, data = d), tau = tau)
}

predire <- function(m, x) {
  do.call(rbind, lapply(seq_along(m$quantiles), function(i) {
    q <- m$tau[i]
    data.frame(x = x, position = seq_along(x), tau = q, quantile = qnom(q),
               estimation = as.numeric(predict(m$quantiles[[i]], data.frame(z = x - 5))))
  }))
}

# Deux courbes voisines se croisent-elles entre 1 et 10 h ?
croisement <- function(m) {
  if (length(m$tau) < 2L) return(FALSE)
  for (i in seq_len(length(m$tau) - 1L)) {
    ecart <- coef(m$quantiles[[i + 1L]]) - coef(m$quantiles[[i]])
    z <- c(-4, 5)
    if (length(ecart) == 3L && ecart[3] > 0) z <- c(z, max(-4, min(5, -ecart[2] / (2 * ecart[3]))))
    valeur <- ecart[1] + ecart[2] * z
    if (length(ecart) == 3L) valeur <- valeur + ecart[3] * z^2
    if (any(valeur < -1e-7)) return(TRUE)
  }
  FALSE
}

perte <- function(r, tau) ifelse(r >= 0, tau * r, (tau - 1) * r)

# Pseudo-R¹ de Koenker et Machado (1999) : réduction de la perte quantile
# par rapport au modèle sans prédicteur (le quantile marginal).
pseudo_R1 <- function(d, forme, tau) {
  d$z <- d$x - 5
  m <- suppressWarnings(rq(formule_rq(forme), tau = tau, data = d))
  v_mod <- sum(perte(residuals(m), tau))
  v_nul <- sum(perte(d$y - quantile(d$y, tau, type = 1), tau))
  c(V_mod = v_mod, V_nul = v_nul, R1 = 1 - v_mod / v_nul)
}

# Les coefficients restent disponibles si l'incertitude ne peut être estimée.
processus <- function(d, forme, grille = seq(0.05, 0.95, by = 0.05), intervalles = FALSE) {
  d$z <- d$x - 5
  f <- formule_rq(forme)
  zc <- qnorm(.975)
  res <- do.call(rbind, lapply(grille, function(q) {
    m <- suppressWarnings(rq(f, tau = q, data = d))
    b <- coef(m)
    se <- rep(NA_real_, length(b))
    if (intervalles) {
      se <- tryCatch({
        s <- summary(m, se = "nid")$coefficients[names(b), 2]
        ifelse(is.finite(s) & s > 0, s, NA_real_)
      }, error = function(e) se, warning = function(w) se)
    }
    data.frame(tau = q, terme = names(b), est = unname(b),
               bas = unname(b - zc * se), haut = unname(b + zc * se))
  }))
  fit <- lm(f, data = d)
  b <- coef(fit)
  se <- rep(NA_real_, length(b))
  if (intervalles) {
    # Variance HC3 des MCO, pour autoriser une variance conditionnelle variable.
    X <- model.matrix(fit)
    inv <- chol2inv(chol(crossprod(X)))
    u <- residuals(fit) / (1 - hatvalues(fit))
    se <- sqrt(diag(inv %*% crossprod(X * u) %*% inv))
  }
  ols <- data.frame(terme = names(b), est = unname(b),
                    bas = unname(b - zc * se), haut = unname(b + zc * se))
  list(rq = res, ols = ols)
}

# =========================================================================
# 3. Graphique principal
# =========================================================================

graphique <- function(d, m, scenario, moyenne = TRUE, theorie = FALSE) {
  grille <- seq(1, 10, length.out = 151)
  courbes <- predire(m, grille)
  courbes$type <- "Quantiles ajustés"
  if (theorie && !(scenario == "extreme" && any(d$point_extreme))) {
    vrai <- courbes
    vrai$estimation <- quantile_vrai(vrai$x, vrai$tau, scenario)
    vrai$type <- "Quantiles théoriques"
    courbes <- rbind(courbes, vrai)
  }
  p <- ggplot() +
    geom_point(data = d[!d$point_extreme, ], aes(x, y), colour = "#647b86", alpha = .5, size = 1.9) +
    geom_point(data = d[d$point_extreme, ], aes(x, y), colour = "#a12036", shape = 17, size = 4.2) +
    geom_line(data = courbes, aes(x, estimation, colour = quantile, linetype = type), linewidth = 1.15) +
    scale_colour_manual(values = palette_q, breaks = qnom(m$tau), name = "Quantile") +
    scale_x_continuous(breaks = 1:10) +
    labs(x = "Durée d'entraînement (h)", y = "Score (points)") + theme_atelier()
  if (moyenne) {
    ligne <- data.frame(x = grille, y = predict(m$moyenne, data.frame(z = grille - 5)))
    p <- p + geom_line(data = ligne, aes(x, y, linetype = "Moyenne (MCO)"), colour = "#18232a", linewidth = 1)
  }
  p + scale_linetype_manual(name = NULL,
    values = c("Quantiles ajustés" = "solid", "Quantiles théoriques" = "dashed", "Moyenne (MCO)" = "dotdash"))
}
