source("global.R", encoding = "UTF-8")

questions <- c(
  "1. Lire Q10, Q50 et Q90" = "parallele",
  "2. Repérer un éventail" = "eventail",
  "3. Comparer moyenne et médiane" = "asymetrie",
  "4. Choisir entre droite et courbe" = "courbure",
  "5. Mesurer l'effet d'une valeur extrême" = "extreme"
)
missions <- list(
  parallele = list(
    "À durée d'entraînement comparable, que nous apprend Q90 sur le résultat au test ?",
    "Comparez Q10, Q50 et Q90 à 3 h, puis à 8 h. Dans quel sens bouge le centre ? L'écart Q90 − Q10 change-t-il autant ?",
    "Q90 est un seuil supérieur estimé à durée donnée. Les trois courbes théoriques montent au même rythme : la médiane se déplace tandis que l'écart entre Q10 et Q90 reste constant dans la population simulée. C'est un simple déplacement de la distribution (modèle de localisation).",
    "Dans « Processus quantile », la pente est à peu près la même pour tous les niveaux : comparez les pentes estimées à la pente théorique, constante d’un quantile à l’autre."
  ),
  eventail = list(
    "Les résultats deviennent-ils plus dispersés à mesure que la durée d'entraînement augmente ?",
    "Passez de 3 h à 8 h. Comparez les écarts Q90 − Q10, puis les variations de Q10, Q50 et Q90 entre les deux durées.",
    "La dispersion augmente : c'est la distribution entière autour de la médiane qui s'élargit. La courbe supérieure monte plus vite que la courbe inférieure. La moyenne seule (MCO) ne montrerait que la montée du centre.",
    "Dans « Processus quantile », la pente augmente avec le niveau du quantile : elle est faible pour Q5 et forte pour Q95. Dans « Distributions conditionnelles », comparez les densités à 2 h et à 9 h sur la même échelle de scores."
  ),
  asymetrie = list(
    "Comment quelques scores élevés peuvent-ils éloigner la moyenne de la médiane ?",
    "Comparez moyenne et médiane pour la même durée. Examinez aussi Q90 − Q50 et Q50 − Q10 dans le tableau des valeurs prédites.",
    "La queue supérieure est plus étendue. La moyenne tient compte de la taille des grandes valeurs et se situe au-dessus de la médiane théorique. Mentionnez la mesure de centre choisie dans votre conclusion.",
    "Dans « Distributions conditionnelles », la densité est nettement asymétrique : la moyenne (pointillé) est à droite de la médiane, et Q90 est beaucoup plus loin de la médiane que Q10."
  ),
  courbure = list(
    "Que perd-on en imposant une pente constante à des résultats qui plafonnent ?",
    "Gardez les données et comparez la droite au modèle quadratique. Regardez la médiane aux extrémités puis les taux sous Q50 par zone de X dans « Vérifier l'ajustement ».",
    "La droite impose la même variation à toutes les durées. La courbe suit le plafonnement simulé. Les taux locaux de la droite s'écartent de 50 % malgré un taux global proche de la cible ; le pseudo-R¹ gagne ici à être lu avec les écarts par zone.",
    "Avec la courbe, affichez les coefficients théoriques dans « Processus quantile ». Le coefficient quadratique de la population est le même à tous les niveaux."
  ),
  extreme = list(
    "Une observation extrême déplace-t-elle autant la moyenne que la médiane ?",
    "Décochez puis cochez « Inclure le point extrême » sans changer la graine. Comparez les deux estimations à la seconde durée et indiquez de combien chacune bouge.",
    "Le point se trouve au bord droit du nuage et très haut. Son ajout modifie surtout la droite des moindres carrés. La médiane reste sensible à certaines observations, notamment lorsque le levier est très fort.",
    "Dans « Processus quantile », comparez les coefficients de la moyenne et des quantiles centraux avec et sans le point."
  )
)
choix_tau <- setNames(taus, qnom(taus))

css <- "
  body { font-size: 18px; }
  .control-label, .radio label, .checkbox label { font-size: 17px; }
  .nav-tabs > li > a { font-size: 18px; font-weight: 600; }
  .form-control, .selectize-input, .selectize-dropdown { font-size: 17px; }
  .btn { font-size: 17px; }
  .irs-single, .irs-from, .irs-to, .irs-min, .irs-max, .irs-grid-text { font-size: 14px !important; }
  .hero-banner { margin: 0 0 18px 0; padding: 20px 30px; border-radius: 10px;
    background: linear-gradient(115deg, #0B4F6C 0%, #216477 55%, #6148a1 100%); color: white; }
  .hero-kicker { font-size: 14px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; opacity: .9; }
  .hero-title { margin: 0; font-size: 34px; font-weight: 700; color: white; }
  .hero-subtitle { margin-top: 6px; font-size: 18px; opacity: .95; }
  .lecture { padding: 12px 16px; background: #eef5f8; border-left: 5px solid #216477; margin: 12px 0; font-size: 18px; line-height: 1.5; }
  .question { font-weight: 700; font-size: 19px; margin-bottom: 6px; }
  .prolongement { margin-top: 8px; font-style: italic; }
  .metric-grid { display: flex; flex-wrap: wrap; gap: 10px; margin: 8px 0 14px 0; }
  .metric-grid .metric-box { flex: 1 1 200px; }
  .metric-box { border: 1px solid #d9d9d9; border-radius: 6px; padding: 10px 12px; background: #fff; }
  .metric-label { font-size: 16px; }
  .metric-value { font-size: 25px; font-weight: 700; }
  .metric-note { font-size: 15px; color: #444; margin-top: 4px; }
  .metric-target { border: 2px solid #216477; background: #f3f9fb; }
  .metric-target .metric-value { color: #216477; }
  .interpret-box { font-size: 18px; line-height: 1.55; }
  .interpret-box h3 { margin-top: 22px; }
  table.table { font-size: 17px; }
  .conditionnel-table { overflow-x: auto; }
  details summary { font-weight: 600; cursor: pointer; margin: 8px 0; }
  .sidebar-note { font-size: 15px; color: #555; }
"
# Virgule décimale sur les curseurs.
js_virgule <- "
$(document).on('shiny:sessioninitialized', function() {
  setTimeout(function() {
    $('.js-range-slider').each(function() {
      var s = $(this).data('ionRangeSlider');
      if (s) s.update({ prettify: function(n) { return String(n).replace('.', ','); } });
    });
  }, 400);
});"

mj <- function(x) gsub(",", "{,}", x, fixed = TRUE)
carte <- function(titre, valeur, cible = FALSE, note = NULL) {
  div(class = paste("metric-box", if (cible) "metric-target" else ""),
      div(class = "metric-label", titre), div(class = "metric-value", valeur),
      if (!is.null(note)) div(class = "metric-note", note))
}

ui <- fluidPage(
  tags$head(tags$style(HTML(css)), tags$script(HTML(js_virgule)),
            tags$script(type = "text/x-mathjax-config",
              HTML("MathJax.Hub.Config({ tex2jax: { inlineMath: [['$','$'], ['\\\\(','\\\\)']] } });"))),
  withMathJax(),
  div(class = "hero-banner avec-manuel",
      div(class = "hero-kicker", "Régression — au-delà de la moyenne"),
      h1(class = "hero-title", "Régression quantile"),
      div(class = "hero-subtitle", "Lire le centre, la dispersion et les queues d'une distribution conditionnelle"),
      # Lien vers le manuel
      tags$head(tags$style(HTML("
  a.lien-manuel { display: inline-block; padding: 8px 20px !important; border: 2px solid #0d6efd !important; border-radius: 8px !important;
    background: #fff !important; color: #0a58ca !important; font-size: 19px; font-weight: 600; line-height: 1.4; white-space: nowrap; text-decoration: none; }
  a.lien-manuel:hover, a.lien-manuel:focus { background: #0d6efd !important; color: #fff !important; }
  @media (max-width: 600px) { a.lien-manuel { padding: 6px 9px !important; font-size: 16px; } }
  .avec-manuel { position: relative; }
  .avec-manuel a.lien-manuel { position: absolute; right: 24px; top: 50%; transform: translateY(-50%); border-color: #fff !important; text-shadow: none; }
  @media (max-width: 900px) { .avec-manuel a.lien-manuel { position: static; transform: none; margin-top: 12px; } }
"))),
      tags$a("📖 Manuel", class = "lien-manuel", target = "_blank", rel = "noopener",
        title = "Ouvrir le manuel : Régression quantile",
        href = "https://dcstats.org/QuantReg/")),

  sidebarLayout(
    sidebarPanel(
      width = 3,
      conditionalPanel("input.onglet != 'intro' && input.onglet != 'calcul'",
        selectInput("scenario", "Mission (scénario)", choices = questions, selectize = FALSE),
        radioButtons("forme", "Forme ajustée", c("Droite" = "droite", "Courbe quadratique" = "courbe")),
        conditionalPanel("input.onglet === 'atelier'",
          selectInput("tau", "Quantiles affichés", choices = choix_tau,
                      selected = c(0.1, 0.5, 0.9), multiple = TRUE),
          sliderInput("positions", "Deux durées à comparer (h)", min = 1, max = 10, value = c(3, 8), step = .5)),
        conditionalPanel("input.onglet === 'atelier' || input.onglet === 'proc'",
          checkboxInput("moyenne", "Afficher la moyenne (MCO)", TRUE),
          checkboxInput("theorie", "Afficher les valeurs théoriques", FALSE)),
        conditionalPanel("input.scenario === 'extreme'", checkboxInput("point", "Inclure le point extrême", TRUE)),
        hr(),
        numericInput("n", "Nombre d'observations", 240, min = 60, max = 1000, step = 20),
        numericInput("graine", "Graine aléatoire", 42, min = 1, max = 999999),
        actionButton("retirer", "Nouvel échantillon"),
        div(style = "margin-top:10px;", downloadButton("donnees", "Télécharger les données (CSV)")),
        div(class = "sidebar-note", style = "margin-top:10px;",
            "Configuration du manuel : 240 observations, graine 42, durées 3 et 8 h, Q10, Q50 et Q90, droite.")
      ),
      conditionalPanel("input.onglet == 'intro' || input.onglet == 'calcul'",
        div(class = "sidebar-note", "Les réglages de la simulation apparaissent dans les onglets Atelier, Distributions conditionnelles et Processus quantile."))
    ),
    mainPanel(
      width = 9,
      tabsetPanel(
        id = "onglet",
        tabPanel("Introduction", value = "intro", uiOutput("intro")),
        tabPanel("Atelier", value = "atelier",
          uiOutput("mission"),
          tabsetPanel(id = "atelier_tab",
            tabPanel("Lire les courbes", value = "courbes",
              plotOutput("courbes", height = "520px"),
              tableOutput("predictions"),
              uiOutput("lecture"),
              tags$details(tags$summary("Vérifier mon interprétation"), uiOutput("corrige")),
              actionButton("suite", "Mission suivante", class = "btn-primary")),
            tabPanel("Lire les coefficients", value = "coef",
              uiOutput("formule"),
              tableOutput("coefficients"),
              plotOutput("profil", height = "340px"),
              uiOutput("profil_texte"),
              downloadButton("resultats", "Télécharger les coefficients (CSV)")),
            tabPanel("Vérifier l'ajustement", value = "diagnostic",
              selectInput("cible", "Quantile à examiner", choices = choix_tau, selected = 0.5),
              uiOutput("cartes_r1"),
              plotOutput("diagnostic", height = "360px"),
              tableOutput("calibration"),
              uiOutput("diagnostic_texte"))
          )),
        tabPanel("Distributions conditionnelles", value = "cond",
          fluidRow(
            column(4, sliderInput("x0", "Première durée (h)", min = 1, max = 10, value = 2, step = .5)),
            column(4, sliderInput("h", "Demi-largeur de la bande (h)", min = .25, max = 2, value = .5, step = .25)),
            column(4, selectInput("tau_c", "Quantile étudié", choices = choix_tau, selected = 0.9))),
          sliderInput("x1", "Seconde durée pour la densité (h)", min = 1, max = 10, value = 9, step = .5),
          plotOutput("g_densite", height = "380px"),
          div(class = "conditionnel-table", tableOutput("t_densites")),
          h4("Comparer les seuils à la première durée"),
          fluidRow(column(7, plotOutput("g_bande", height = "400px")),
                   column(5, div(class = "conditionnel-table", tableOutput("t_cond")))),
          uiOutput("txt_cond")),
        tabPanel("Processus quantile", value = "proc",
          tags$details(tags$summary("Pour aller plus loin"),
            checkboxInput("incertitude", "Afficher les intervalles ponctuels à 95 %", FALSE)),
          uiOutput("proc_intro"),
          plotOutput("g_proc", height = "520px"),
          uiOutput("txt_proc")),
        tabPanel("Comprendre le calcul", value = "calcul",
          h3("Pourquoi Q90 pénalise davantage les sous-prédictions"),
          div(class = "interpret-box",
            p("Un résidu est la valeur observée moins la valeur proposée. Un résidu positif signifie que la proposition est trop basse. ",
              "Pour Q90, une unité de sous-prédiction coûte 0,90 et une unité de sur-prédiction coûte 0,10.")),
          fluidRow(
            column(5,
              selectInput("tau_calcul", "Quantile visé", choix_tau, selected = 0.9),
              sliderInput("seuil", "Seuil proposé", min = 8, max = 27, value = 15, step = .5),
              uiOutput("perte_texte"), tableOutput("pertes")),
            column(7,
              plotOutput("perte", height = "380px"),
              plotOutput("g_rho", height = "300px"))),
          uiOutput("calcul_texte"))
      )
    )
  )
)

server <- function(input, output, session) {
  observeEvent(input$suite, {
    ids <- unname(questions)
    updateSelectInput(session, "scenario", selected = ids[match(input$scenario, ids) %% length(ids) + 1L])
  })
  observeEvent(input$retirer, {
    actuelle <- input$graine
    nouvelle <- if (isTRUE(actuelle >= 1 && actuelle <= 999999 && actuelle == floor(actuelle))) {
      (actuelle - 1L + sample.int(999998L, 1L)) %% 999999L + 1L
    } else sample.int(999999L, 1L)
    updateNumericInput(session, "graine", value = nouvelle)
  })
  observeEvent(input$commencer, updateTabsetPanel(session, "onglet", "atelier"))

  donnees <- reactive({
    req(input$scenario)
    n <- input$n; graine <- input$graine
    validate(need(isTRUE(n >= 60 && n <= 1000 && n == floor(n)), "Entrez un effectif entier de 60 à 1 000."),
             need(isTRUE(graine >= 1 && graine <= 999999 && graine == floor(graine)), "Entrez une graine entière de 1 à 999 999."))
    simuler(input$scenario, n, graine, isTRUE(input$point))
  })
  niveaux <- reactive(sort(as.numeric(input$tau)))
  ajustements <- reactive({
    validate(need(length(niveaux()) > 0L, "Choisissez au moins un quantile à afficher."))
    ajuster(donnees(), input$forme, niveaux())
  })
  decrire <- reactive({ req(input$positions); predire(ajustements(), input$positions) })

  # ---- Introduction ----------------------------------------------------------
  output$intro <- renderUI({
    lien <- if (file.exists("www/Manuel_regression_quantile.pdf"))
      p(tags$a(href = "Manuel_regression_quantile.pdf", target = "_blank", "Ouvrir le manuel (PDF)"))
    withMathJax(div(class = "interpret-box",
      h3("Une même durée, des résultats différents"),
      p("À durée d'entraînement identique, certains élèves obtiennent des scores faibles et d'autres des scores élevés. ",
        "La régression des moindres carrés (MCO) décrit comment la ", strong("moyenne"), " des scores varie avec la durée. ",
        "La ", strong("régression quantile"), " décrit comment varient aussi les ", strong("seuils"), " : le score sous lequel se trouvent 10 %, 50 % ou 90 % des élèves qui se sont entraînés le même nombre d'heures."),
      p("Pour un niveau $\\tau$ entre 0 et 1, le quantile conditionnel $Q_\\tau(Y \\mid X = x)$ est la valeur sous laquelle se trouve la proportion $\\tau$ des scores à la durée $x$. ",
        "Q50 est la médiane conditionnelle ; Q10 et Q90 encadrent les 80 % centraux."),
      h3("Trois gestes à maîtriser"),
      tags$ol(
        tags$li("Fixer une durée et lire une courbe ", strong("verticalement"), " pour obtenir un seuil."),
        tags$li("Suivre ", strong("le même quantile"), " entre deux durées pour exprimer le déplacement de ce seuil."),
        tags$li("Mesurer ", strong("l'écart entre deux quantiles"), " à une même durée, puis comparer cet écart à différentes durées.")),
      h3("Les onglets"),
      tags$ul(
        tags$li(strong("Atelier"), " : cinq missions guidées, chacune avec un scénario simulé, une question, une consigne et un corrigé. Les sous-onglets permettent de lire les courbes, les coefficients et la qualité de l'ajustement."),
        tags$li(strong("Distributions conditionnelles"), " : ce que représente un quantile conditionnel, comparé au quantile de tous les scores et au quantile d'une tranche de durées."),
        tags$li(strong("Processus quantile"), " : les coefficients des quantiles de Q5 à Q95, par pas de cinq points de pourcentage, et le repère des MCO. Les intervalles ponctuels sont facultatifs."),
        tags$li(strong("Comprendre le calcul"), " : la perte quantile sur un petit jeu de huit scores, pour voir pourquoi la minimisation conduit à un quantile.")),
      h3("Un parcours suggéré"),
      tags$ol(
        tags$li("Commencez par ", strong("Comprendre le calcul"), " avec Q50 puis Q90 : où se trouve le minimum de la perte ?"),
        tags$li("Faites les missions 1 et 2 de l'", strong("Atelier"), " en comparant chaque fois les quantiles ajustés et théoriques."),
        tags$li("Ouvrez ", strong("Processus quantile"), " pour les scénarios parallèle puis éventail : la pente dépend-elle du niveau du quantile ?"),
        tags$li("Terminez par les missions 3 à 5 et le diagnostic par zones.")),
      p("Les scores sont simulés : on connaît donc les vrais quantiles de la population, ce qui permet de distinguer le phénomène, les fluctuations de l'échantillon et le choix de la forme du modèle."),
      lien,
      actionButton("commencer", "Commencer la première mission", class = "btn-primary")
    ))
  })

  # ---- Atelier : courbes ------------------------------------------------------
  output$mission <- renderUI({
    m <- missions[[input$scenario]]
    div(class = "lecture", div(class = "question", m[[1]]), m[[2]])
  })
  output$corrige <- renderUI({
    m <- missions[[input$scenario]]
    div(class = "lecture", p(m[[3]]), p(class = "prolongement", "Pour aller plus loin : ", m[[4]]))
  })

  output$courbes <- renderPlot({
    d <- donnees()
    p <- graphique(d, ajustements(), input$scenario, input$moyenne, input$theorie)
    p + geom_vline(xintercept = input$positions, linetype = "dotted", colour = "#3d4e59") +
      geom_point(data = decrire(), aes(x, estimation, colour = quantile), size = 3.5)
  }, res = 96)

  tableau_pred <- reactive({
    a <- decrire(); xx <- input$positions
    ens <- data.frame(Seuil = qnom(niveaux()),
                      premier = a$estimation[a$position == 1L], second = a$estimation[a$position == 2L])
    if (isTRUE(input$moyenne)) {
      moy <- as.numeric(predict(ajustements()$moyenne, data.frame(z = xx - 5)))
      ens <- rbind(ens, data.frame(Seuil = "Moyenne (MCO)", premier = moy[1], second = moy[2]))
    }
    ens$var <- ens$second - ens$premier
    names(ens) <- c("Seuil", paste0("À ", fr(xx[1], 1), " h"), paste0("À ", fr(xx[2], 1), " h"), "Variation (points)")
    ens
  })
  output$predictions <- renderTable(tab_fr(tableau_pred()), striped = TRUE, align = "lrrr")

  output$lecture <- renderUI({
    a <- decrire(); xx <- input$positions
    q <- if (0.5 %in% niveaux()) 0.5 else niveaux()[1]
    cible <- a[a$tau == q, ]
    notes <- tagList(p(sprintf("À %s h, %s vaut %s points : le modèle situe environ %s %% des scores de cette durée à ce seuil ou en dessous. Entre %s et %s h, ce seuil varie de %s points.",
                               fr(xx[1], 1), qnom(q), fr(cible$estimation[1]), fr(q * 100, 0),
                               fr(xx[1], 1), fr(xx[2], 1), fmt_sgn(diff(cible$estimation)))))
    if (all(c(.1, .9) %in% niveaux())) {
      larg <- a$estimation[a$tau == .9] - a$estimation[a$tau == .1]
      if (all(larg >= 0))
        notes <- tagList(notes, p(sprintf("La largeur Q90 − Q10 passe de %s à %s points. Elle décrit l'étendue des 80 %% centraux estimés à chacune des deux durées.",
                                          fr(larg[1]), fr(larg[2]))))
    }
    if (input$scenario == "extreme" && .5 %in% niveaux() && isTRUE(input$moyenne)) {
      d <- donnees()
      if (any(d$point_extreme)) {
        avant <- ajuster(d[!d$point_extreme, ], input$forme, .5); apres <- ajustements(); b <- xx[2]
        mco <- function(m) as.numeric(predict(m$moyenne, data.frame(z = b - 5)))
        notes <- tagList(notes, p(sprintf("À %s h, l'ajout du point fait passer la moyenne de %s à %s points (%s) et la médiane de %s à %s points (%s).",
          fr(b, 1), fr(mco(avant)), fr(mco(apres)), fmt_sgn(mco(apres) - mco(avant)),
          fr(predire(avant, b)$estimation), fr(predire(apres, b)$estimation[niveaux() == .5]),
          fmt_sgn(predire(apres, b)$estimation[niveaux() == .5] - predire(avant, b)$estimation))))
      }
    }
    if (input$scenario == "extreme" && input$theorie && any(donnees()$point_extreme))
      notes <- tagList(notes, p("Les courbes théoriques s'affichent lorsque le point ajouté est retiré."))
    if (croisement(ajustements()))
      notes <- tagList(notes, p(strong("Courbes croisées. "),
        "Au moins une paire de quantiles est dans le mauvais ordre entre 1 et 10 h. Interprétez un intervalle seulement lorsque ses bornes sont ordonnées."))
    if (min(nrow(donnees()) * pmin(niveaux(), 1 - niveaux())) < 10)
      notes <- tagList(notes, p("Les quantiles les plus extrêmes s'appuient ici sur une queue peu fournie (moins de 10 observations attendues au-delà du seuil). Changez de graine pour voir leur sensibilité."))
    div(class = "lecture", notes)
  })

  # ---- Atelier : coefficients ---------------------------------------------------
  resultats <- reactive({
    m <- ajustements()
    do.call(rbind, lapply(seq_along(m$quantiles), function(i) {
      b <- coef(m$quantiles[[i]])
      data.frame(Quantile = qnom(m$tau[i]), Terme = unname(nom_termes[names(b)]), Coefficient = unname(b))
    }))
  })
  output$formule <- renderUI({
    f <- if (input$forme == "droite") "Q_\\tau(Y \\mid X) = b_0 + b_1 (X - 5)" else "Q_\\tau(Y \\mid X) = b_0 + b_1 (X - 5) + b_2 (X - 5)^2"
    withMathJax(div(class = "lecture", p(paste0("$$", f, "$$")),
      p("Le prédicteur est centré à 5 h : $b_0$ est le seuil estimé à 5 h. ",
        if (input$forme == "droite") "$b_1$ est la variation du seuil par heure supplémentaire, la même à toutes les durées."
        else "$b_1$ est la pente à 5 h ; la pente à la durée $x$ vaut $b_1 + 2 b_2 (x - 5)$ et change avec $X$ dès que $b_2 \\neq 0$."),
      p("Chaque quantile a ses propres coefficients : ils sont estimés séparément, en minimisant chacun sa propre perte.")))
  })
  output$coefficients <- renderTable({
    r <- resultats()
    w <- reshape(r, idvar = "Terme", timevar = "Quantile", direction = "wide")
    names(w) <- sub("Coefficient.", "", names(w), fixed = TRUE)
    if (isTRUE(input$moyenne)) w[["MCO"]] <- unname(coef(ajustements()$moyenne))
    tab_fr(w, 3)
  }, striped = TRUE)
  output$profil <- renderPlot({
    a <- decrire()
    v <- a[a$position == 2, ]; v$delta <- v$estimation - a$estimation[a$position == 1]
    xx <- input$positions
    g <- ggplot(v, aes(tau, delta)) + geom_line(colour = "#216477", linewidth = 1) +
      geom_point(size = 3.5, colour = "#216477") + geom_hline(yintercept = 0, linetype = "dotted") +
      scale_x_continuous(breaks = niveaux(), labels = qnom(niveaux())) +
      labs(x = "Quantile", y = "Variation (points)",
           title = paste0("Variation de chaque seuil entre ", fr(xx[1], 1), " h et ", fr(xx[2], 1), " h")) + theme_atelier(16)
    if (isTRUE(input$moyenne)) {
      mo <- as.numeric(predict(ajustements()$moyenne, data.frame(z = xx - 5)))
      g <- g + geom_hline(yintercept = diff(mo), linetype = "dotdash", colour = "#18232a") +
        annotate("text", x = min(niveaux()), y = diff(mo), label = "MCO", vjust = -0.5, hjust = 0, size = 5)
    }
    g
  }, res = 96)
  output$profil_texte <- renderUI(div(class = "lecture",
    p("Des points à la même hauteur indiquent que les seuils affichés varient autant entre les deux durées. ",
      "Une tendance croissante indique que les seuils hauts progressent davantage que les seuils bas. Leur écart augmente si les seuils restent ordonnés. ",
      "L'onglet « Processus quantile » montre comment les coefficients varient de Q5 à Q95.")))

  # ---- Atelier : diagnostic -------------------------------------------------------
  verification <- reactive({
    d <- donnees(); q <- as.numeric(req(input$cible))
    m <- ajuster(d, input$forme, q)
    d$residu <- d$y - as.numeric(predict(m$quantiles[[1]], newdata = transform(d, z = x - 5)))
    d$zone <- cut(d$x, c(1, 4, 7, 10), include.lowest = TRUE, labels = c("1 à 4 h", "> 4 à 7 h", "> 7 à 10 h"))
    d
  })
  output$cartes_r1 <- renderUI({
    d <- donnees(); q <- as.numeric(req(input$cible))
    r_d <- pseudo_R1(d, "droite", q); r_c <- pseudo_R1(d, "courbe", q)
    div(class = "metric-grid",
      carte(paste0("Pseudo-R¹ de ", qnom(q), " : droite"), fr(r_d["R1"], 3), cible = input$forme == "droite",
            note = "Réduction de la perte quantile par rapport au seul quantile marginal."),
      carte(paste0("Pseudo-R¹ de ", qnom(q), " : courbe"), fr(r_c["R1"], 3), cible = input$forme == "courbe",
            note = "Une courbe a toujours une perte au plus égale à celle de la droite."))
  })
  output$diagnostic <- renderPlot({
    ggplot(verification(), aes(x, residu)) +
      geom_vline(xintercept = c(4, 7), linetype = "dotted", colour = "#77919b") +
      geom_hline(yintercept = 0, colour = "#9a431e", linewidth = .9) +
      geom_point(alpha = .65, colour = "#216477", size = 2) +
      labs(x = "Durée d'entraînement (h)", y = "Score − quantile ajusté") + theme_atelier(16)
  }, res = 96)
  output$calibration <- renderTable({
    d <- verification(); tol <- 1e-7
    blocs <- c(list(Global = d$residu), split(d$residu, d$zone))
    out <- do.call(rbind, lapply(names(blocs), function(zone) {
      r <- blocs[[zone]]
      data.frame(Zone = zone, n = length(r), "Sous la courbe (%)" = 100 * mean(r < -tol),
                 "Sur la courbe (%)" = 100 * mean(abs(r) <= tol), "Au-dessus (%)" = 100 * mean(r > tol), check.names = FALSE)
    }))
    out$n <- as.character(out$n)
    tab_fr(out, 1)
  }, striped = TRUE, align = "lrrrr")
  output$diagnostic_texte <- renderUI({
    q <- as.numeric(input$cible)
    div(class = "lecture",
      p(sprintf("Cible pour %s : %s %% des scores sous le seuil, à chaque durée. Quelques points se trouvent exactement sur la courbe (c'est une propriété de la régression quantile) ; comparez la cible à « Sous » et à « Sous + Sur ».",
                qnom(q), fr(100 * q, 0))),
      p("Le taux global est proche de la cible par construction. Des écarts systématiques entre zones peuvent signaler une forme mal choisie. ",
        "Le pseudo-R¹ de Koenker et Machado compare la perte du modèle à celle d'un seuil constant ; il ne peut pas diminuer quand le modèle quadratique ajoute un terme à la droite sur les mêmes données. Le tableau par zones montre où la répartition des scores de part et d’autre du seuil change."))
  })

  # ---- Distributions conditionnelles --------------------------------------------
  cond <- reactive({
    d <- donnees()
    x0 <- req(input$x0); h <- req(input$h); q <- as.numeric(req(input$tau_c))
    bornes <- c(max(1, x0 - h), min(10, x0 + h))
    bande <- d$x >= bornes[1] - 1e-9 & d$x <= bornes[2] + 1e-9
    m <- ajuster(d, input$forme, q)
    list(d = d, x0 = x0, bornes = bornes, q = q, bande = bande, modele = m,
         marg = unname(quantile(d$y, q, type = 1)),
         emp = if (sum(bande) > 0) unname(quantile(d$y[bande], q, type = 1)) else NA,
         ajuste = as.numeric(predict(m$quantiles[[1]], data.frame(z = x0 - 5))),
         vrai = quantile_vrai(x0, q, input$scenario))
  })
  output$g_bande <- renderPlot({
    s <- cond(); d <- s$d; d$bande <- s$bande
    grille <- seq(1, 10, length.out = 151)
    courbe <- data.frame(x = grille, y = predire(s$modele, grille)$estimation)
    ggplot(d, aes(x, y)) +
      annotate("rect", xmin = s$bornes[1], xmax = s$bornes[2], ymin = -Inf, ymax = Inf, fill = "#FDD49E", alpha = .45) +
      geom_point(data = d[!d$point_extreme, ], aes(colour = bande), size = 1.9, alpha = .7, show.legend = FALSE) +
      geom_point(data = d[d$point_extreme, ], shape = 17, colour = "#a12036", size = 3.8) +
      scale_colour_manual(values = c(`FALSE` = "#9fb3bd", `TRUE` = "#b34c26")) +
      geom_line(data = courbe, aes(x, y), colour = palette_q[qnom(s$q)], linewidth = 1.2) +
      geom_hline(yintercept = s$marg, linetype = "dashed", colour = "#18232a", linewidth = .9) +
      annotate("segment", x = s$bornes[1], xend = s$bornes[2], y = s$emp, yend = s$emp,
               colour = "#b34c26", linewidth = 1.2, na.rm = TRUE) +
      annotate("point", x = s$x0, y = s$ajuste, size = 5, colour = palette_q[qnom(s$q)]) +
      annotate("label", x = 1, y = s$marg, label = paste(qnom(s$q), "marginal"), hjust = 0, vjust = -0.3, size = 4.5) +
      scale_x_continuous(breaks = 1:10) +
      labs(x = "Durée d'entraînement (h)", y = "Score (points)",
           title = paste0("Trois façons de calculer ", qnom(s$q)),
           subtitle = paste0("Bande : ", sum(s$bande), " élèves, de ", fr(s$bornes[1], 2), " à ", fr(s$bornes[2], 2), " h")) +
      theme_atelier(15)
  }, res = 96)
  densites <- reactive({
    xx <- c(req(input$x0), req(input$x1))
    sc <- req(input$scenario)
    q <- as.numeric(req(input$tau_c))
    noms <- paste0(c("A", "B"), " · ", fr(xx, 1), " h")
    seuils <- data.frame(
      duree = factor(noms, levels = noms),
      Q10 = quantile_vrai(xx, .1, sc), Q50 = quantile_vrai(xx, .5, sc),
      Q90 = quantile_vrai(xx, .9, sc), choix = quantile_vrai(xx, q, sc),
      moyenne = moyenne_vraie(xx, sc)
    )
    points <- range(quantile_vrai(xx, .001, sc), quantile_vrai(xx, .999, sc))
    d <- do.call(rbind, lapply(seq_along(xx), function(i) {
      debut <- if (sc == "asymetrie") forme_vraie(xx[i], sc) - 6 * log(2) else points[1]
      yy <- sort(unique(c(seq(debut, points[2], length.out = 600), seuils$choix[i])))
      data.frame(duree = seuils$duree[i], y = yy, f = densite_vraie(yy, xx[i], sc),
                 ombre = yy <= seuils$choix[i])
    }))
    list(d = d, seuils = seuils, q = q)
  })
  output$t_densites <- renderTable({
    s <- densites()$seuils
    tab_fr(data.frame(Durée = s$duree, Q10 = s$Q10, Q50 = s$Q50, Q90 = s$Q90,
                      "Largeur Q90 − Q10 (points)" = s$Q90 - s$Q10, check.names = FALSE))
  }, striped = TRUE, align = "lrrrr")
  output$g_densite <- renderPlot({
    s <- densites()
    traits <- reshape(s$seuils[c("duree", "Q10", "Q50", "Q90")],
                      idvar = "duree", varying = list(c("Q10", "Q50", "Q90")),
                      timevar = "niveau", times = c("Q10", "Q50", "Q90"),
                      v.names = "seuil", direction = "long")
    g <- ggplot(s$d, aes(y, f)) +
      geom_area(data = s$d[s$d$ombre, ], fill = palette_q[qnom(s$q)], alpha = .35) +
      geom_line(linewidth = 1, colour = "#216477") +
      geom_vline(data = traits, aes(xintercept = seuil, colour = niveau), linewidth = .65) +
      geom_vline(data = s$seuils, aes(xintercept = moyenne), linetype = "dotted", linewidth = .9) +
      scale_colour_manual(name = NULL, values = palette_q) +
      facet_wrap(~duree, nrow = 1) +
      labs(x = "Score (points)", y = "Densité",
           title = "Distributions théoriques des scores",
           subtitle = paste0("Aire colorée : ", qnom(s$q), " (", fr(100 * s$q, 0),
                             " %) · Moyenne en pointillé")) +
      theme_atelier(15)
    if (!s$q %in% c(.1, .5, .9)) {
      g <- g + geom_vline(data = s$seuils, aes(xintercept = choix), colour = palette_q[qnom(s$q)],
                          linetype = "dashed", linewidth = .75)
    }
    g
  }, res = 96)
  output$t_cond <- renderTable({
    s <- cond()
    tab_fr(data.frame(
      "Méthode" = c(paste0("Quantile marginal (", nrow(s$d), " élèves)"), paste0("Quantile empirique de la bande (", sum(s$bande), " élèves)"),
                    paste0("Quantile conditionnel ajusté (", if (input$forme == "droite") "droite" else "courbe", ")"), "Quantile théorique de la population"),
      "Valeur (points)" = c(s$marg, s$emp, s$ajuste, s$vrai), check.names = FALSE))
  }, striped = TRUE, align = "lr")
  output$txt_cond <- renderUI({
    s <- cond()
    withMathJax(div(class = "lecture",
      p("Le ", strong("quantile marginal"), " mélange toutes les durées : il dépend de la composition de l'échantillon et ne répond pas à la question « quel score à ", fr(s$x0, 1), " h ? »."),
      p("Le ", strong("quantile empirique de la bande"), " correspond au segment orange. Il utilise les ",
        sum(s$bande), " élèves de la tranche et peut être instable avec un petit effectif."),
      if (any(s$d$point_extreme))
        p("Le triangle représente le point ajouté. Il fait partie de l’échantillon et compte dans la bande s’il s’y trouve. Les densités théoriques décrivent la population simulée de départ."),
      p("Le ", strong("quantile conditionnel ajusté"), " utilise tous les élèves et une forme supposée pour la relation : sa valeur dépend de la forme choisie. ",
        "Dans la population, $P(Y \\le ", mj(fr(s$vrai)), " \\mid X = ", mj(fr(s$x0, 1)), ") = ", mj(fr(s$q, 2)), "$ : c'est l'aire colorée sous la densité.")))
  })

  # ---- Processus quantile ---------------------------------------------------------
  proc <- reactive(processus(donnees(), req(input$forme), intervalles = isTRUE(input$incertitude)))
  theorie_proc <- reactive({
    req(input$scenario, input$forme)
    isTRUE(input$theorie) &&
      !(input$scenario == "extreme" && any(donnees()$point_extreme)) &&
      !(input$scenario == "courbure" && input$forme == "droite")
  })
  output$proc_intro <- renderUI(div(class = "lecture",
    p("Chaque point représente un coefficient estimé pour un quantile. Comparez sa valeur de Q5 à Q95.",
      if (isTRUE(input$moyenne)) " Le trait noir représente le même coefficient de la régression de la moyenne (MCO)."),
    if (theorie_proc()) p("Le tireté rouge indique le coefficient du modèle qui a généré la population simulée.")
    else if (isTRUE(input$theorie)) {
      p(if (input$scenario == "courbure") "La population simulée suit une courbe. Sélectionnez « Courbe quadratique » pour afficher ses coefficients théoriques."
        else "Retirez le point ajouté pour comparer les coefficients à ceux de la population simulée de départ.")
    },
    if (isTRUE(input$incertitude)) p(
      "Les barres bleues montrent les intervalles ponctuels approximatifs à 95 % des coefficients quantiles (méthode nid).",
      if (isTRUE(input$moyenne)) " Le gris indique l’intervalle ponctuel du coefficient des MCO (erreur type robuste HC3).",
      " La couverture s’applique à chaque coefficient pris isolément. Le chevauchement de deux intervalles ne permet pas de tester leur différence."
    )))
  output$g_proc <- renderPlot({
    pr <- proc()
    lab <- c("(Intercept)" = "Constante à 5 h", z = "Pente à 5 h (points/h)", "I(z^2)" = "Coefficient quadratique")
    r <- pr$rq; r$terme <- factor(lab[r$terme], levels = lab)
    o <- pr$ols; o$terme <- factor(lab[o$terme], levels = lab)
    g <- ggplot(r, aes(tau, est))
    if (isTRUE(input$moyenne) && isTRUE(input$incertitude)) {
      g <- g + geom_rect(data = o, aes(xmin = -Inf, xmax = Inf, ymin = bas, ymax = haut),
                         inherit.aes = FALSE, fill = "grey75", alpha = .45)
    }
    if (isTRUE(input$moyenne)) {
      g <- g + geom_hline(data = o, aes(yintercept = est), colour = "#18232a", linewidth = .9)
    }
    if (isTRUE(input$incertitude)) {
      g <- g + geom_linerange(data = r[is.finite(r$bas), ], aes(ymin = bas, ymax = haut),
                              colour = "#77a9c4", linewidth = .8)
    }
    g <- g + geom_line(colour = "#216477", linewidth = 1) + geom_point(colour = "#216477", size = 2.3) +
      facet_wrap(~terme, scales = "free_y", ncol = 2) +
      scale_x_continuous(breaks = c(.1, .25, .5, .75, .9), labels = c("Q10", "Q25", "Q50", "Q75", "Q90")) +
      labs(x = "Niveau du quantile", y = "Coefficient") + theme_atelier(16) +
      theme(strip.text = element_text(size = 14, face = "bold"))
    if (theorie_proc()) {
      tg <- seq(.05, .95, by = .01)
      cv <- t(vapply(tg, coef_vrai, numeric(nrow(o)), scenario = input$scenario, forme = input$forme))
      th <- data.frame(tau = rep(tg, ncol(cv)), est = as.vector(cv),
                       terme = factor(rep(lab[seq_len(ncol(cv))], each = length(tg)), levels = lab))
      g <- g + geom_line(data = th, colour = "#D7301F", linetype = "dashed", linewidth = 1)
    }
    g
  }, res = 96)
  output$txt_proc <- renderUI({
    pr <- proc()
    r <- subset(pr$rq, terme == "z" & round(tau, 2) %in% c(.1, .9))
    o <- subset(pr$ols, terme == "z")
    lib <- function(x) {
      if (isTRUE(input$incertitude) && is.finite(x$bas))
        sprintf("%s [%s à %s]", fr(x$est), fr(x$bas), fr(x$haut))
      else fr(x$est)
    }
    div(class = "lecture",
      p(sprintf("%s en points par heure. Q10 : %s. Q90 : %s.",
                if (input$forme == "courbe") "Pentes locales à 5 h" else "Pentes",
                lib(r[1, ]), lib(r[2, ])),
        if (isTRUE(input$moyenne)) paste0(" MCO : ", lib(o), ".")),
      p(if (input$forme == "courbe")
          "Ces pentes décrivent le déplacement des seuils au voisinage de 5 h. Le coefficient quadratique indique comment chaque pente évolue avec la durée."
        else "Les pentes indiquent de combien chaque seuil varie par heure supplémentaire sur le domaine étudié."),
      p("Des pentes proches indiquent que les seuils représentés se déplacent à des rythmes comparables.",
        " Si Q90 monte plus vite que Q10, leur écart s’élargit là où les seuils sont ordonnés.",
        " Pour comparer moyenne et médiane à 5 h, regardez aussi leurs constantes."),
      if (isTRUE(input$incertitude) && anyNA(pr$rq$bas))
        p("Certains intervalles quantiles sont absents. La méthode nid n’a pas fourni d’estimation exploitable pour ces points."))
  })

  # ---- Téléchargements -------------------------------------------------------------
  output$donnees <- downloadHandler(
    filename = function() "donnees-quantiles.csv",
    content = function(file) write.csv2(donnees(), file, row.names = FALSE, fileEncoding = "UTF-8"))
  output$resultats <- downloadHandler(
    filename = function() "coefficients-quantiles.csv",
    content = function(file) write.csv2(resultats(), file, row.names = FALSE, fileEncoding = "UTF-8"))

  # ---- Comprendre le calcul ----------------------------------------------------------
  scores <- c(8, 10, 11, 14, 17, 19, 23, 27)
  calcul <- reactive({
    r <- scores - input$seuil
    data.frame(Score = scores, "Résidu" = r, Perte = perte(r, as.numeric(input$tau_calcul)), check.names = FALSE)
  })
  output$pertes <- renderTable(tab_fr(calcul(), c(0, 1, 2)), striped = TRUE, align = "rrr")
  output$perte_texte <- renderUI(div(class = "metric-grid",
    carte("Perte totale", fr(sum(calcul()$Perte)), cible = TRUE),
    carte("Scores sous le seuil", paste0(sum(scores < input$seuil), " sur 8"))))
  output$perte <- renderPlot({
    seuils <- seq(min(scores), max(scores), by = .1); q <- as.numeric(input$tau_calcul)
    cout <- vapply(seuils, function(s) sum(perte(scores - s, q)), numeric(1))
    ggplot(data.frame(seuil = seuils, cout = cout), aes(seuil, cout)) +
      geom_line(colour = "#216477", linewidth = 1.2) +
      geom_rug(data = data.frame(s = scores), aes(x = s), inherit.aes = FALSE, length = unit(.04, "npc")) +
      annotate("point", x = input$seuil, y = sum(calcul()$Perte), colour = "#b34c26", size = 4) +
      labs(x = "Seuil proposé", y = "Somme des pertes", title = paste("Perte totale selon le seuil,", qnom(q))) + theme_atelier(16)
  }, res = 96)
  output$g_rho <- renderPlot({
    q <- as.numeric(input$tau_calcul); u <- seq(-10, 10, by = .1)
    ggplot(data.frame(u = u, r = perte(u, q)), aes(u, r)) +
      geom_line(colour = "#6148a1", linewidth = 1.2) + geom_vline(xintercept = 0, linetype = "dotted") +
      annotate("text", x = -6, y = perte(-6, q), label = paste0("pente ", fr(q - 1, 2)), vjust = -0.8, size = 5) +
      annotate("text", x = 6, y = perte(6, q), label = paste0("pente ", fr(q, 2)), vjust = -0.8, size = 5) +
      labs(x = "Résidu u = score − seuil", y = "Perte", title = "La fonction de perte quantile") + theme_atelier(16)
  }, res = 96)
  output$calcul_texte <- renderUI({
    q <- as.numeric(input$tau_calcul)
    withMathJax(div(class = "lecture",
      p("La perte d'une observation est $\\rho_\\tau(u) = \\tau\\,u$ si le résidu $u$ est positif et $(1-\\tau)\\,|u|$ s'il est négatif : une droite brisée en 0 (graphique du bas). ",
        "Entre deux scores, déplacer le seuil d'une unité vers le haut ajoute $1-\\tau$ pour chaque score en dessous et retire $\\tau$ pour chaque score au-dessus. ",
        "La perte totale baisse tant que moins de $n\\tau$ scores sont sous le seuil, puis remonte : le minimum est atteint au quantile de niveau $\\tau$."),
      p(sprintf("Ici, n τ = 8 × %s = %s.", fr(q, 2), fr(8 * q, 2)),
        if (abs(8 * q - round(8 * q)) < 1e-9) " Ce nombre est entier : la perte est plate entre deux scores consécutifs, et tout seuil de cet intervalle est un minimum." else "")))
  })
}

shinyApp(ui, server)
