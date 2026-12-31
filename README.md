# Régression quantile

**Simuler et analyser une régression quantile.**

Cette application Shiny, entièrement en français, fait partie de [DCStats](https://dcstats.org), un ensemble gratuit d'applications et de manuels pour apprendre les statistiques.

- [Utiliser l'application en ligne](https://shiny.dcstats.org/QuantReg/)
- [Consulter le manuel pédagogique](https://dcstats.org/QuantReg/)

## Dans l'application

- Introduction
- Atelier
- Lire les courbes
- Lire les coefficients
- Vérifier l'ajustement
- Distributions conditionnelles
- Processus quantile
- Comprendre le calcul

## Exécuter l'application localement

Installez R, puis les paquets nécessaires :

```r
install.packages(c("shiny", "ggplot2", "quantreg", "withr"))
```

Depuis le dossier du dépôt :

```r
shiny::runApp()
```

## Licence

Code de l'application : GPL-3.0. Voir le fichier `LICENSE`.

Manuel (dossier `Manuel/`) : [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.fr). Vous pouvez le copier, l'adapter et le distribuer à des fins non commerciales, en citant l'auteur et en partageant vos adaptations sous la même licence.

## Auteur

Daniel Coulombe, Ph.D. — <https://dcstats.org>
