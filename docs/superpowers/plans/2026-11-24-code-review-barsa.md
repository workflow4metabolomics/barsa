# Revue de code complète du package barsa — Plan

> **For agentic workers:** REQUIRED SUB-SKILL: exécution inline dans la session (livrable = rapport, aucune modification de code). Étapes en cases à cocher (`- [ ]`).

**Goal:** Produire `review/code-review-2026-11-24.md` : revue exhaustive (code mort, redondance, qualité de code, tests, documentation) du package R `barsa`, plus recommandations de génie logiciel, priorisées.

**Architecture:** Analyse statique de tous les fichiers (`R/`, `tests/`, `man/`, `vignettes/`, `DESCRIPTION`, `NAMESPACE`, `inst/extdata`), doublée d'une vérification dynamique sous R (`testthat`, `R CMD check`, `covr`, `lintr`) tant que R est installable.

**Tech Stack:** R, testthat (ed. 3), roxygen2, R CMD check, lintr, covr.

**Spec / design approuvé:** structure du rapport validée par l'utilisateur (résumé, méthodo, code mort, redondance, qualité, tests, docs, recommandations SE, priorités). Ajout approuvé : installer R et outiller la revue avec des vérifications exécutées.

## Contraintes globales

- Ne **modifier aucun fichier de code** (option 1 choisie : rapport seul).
- Rapport en français, dans `review/code-review-2026-11-24.md`.
- Constats sourcés : fichier + numéro de ligne.
- Ne rien affirmer sur les tests sans les avoir exécutés (si R opérationnel).
- Périmètre : branche actuelle `review_by_superpower` (= master `f927434`).

## Focus de revue (entrées risquées)

Le spec du package (DESCRIPTION/vignettes) promet : annotation COSY/HMBC/HSQC/JRES/TOCSY, tolérances, score de présence, unicité, combinaison multi-séquences. Les entrées les plus susceptibles de casser :

1. Une séquence seule vs plusieurs séquences dans `annotation_rmn2d_all()` (chemin `length(data_2d) >= 2`) — le résultat `combination` doit rester un data.frame vide et le nom des éléments retournés cohérent.
2. Donnée vide / aucune annotation → `annotation_graph()` doit retourner NULL sans erreur.
3. `data_2d != "NA"` : comparaison de data.frames à une chaîne — type risqué.
4. Taille 0 des data.frames internes de bdd → score Inf/NaN (division par `nb_peaks_metabolite`).
5. Incohérence de défauts `dec` (doc vs code) dans `read_csv_file`.

---

### Tâche 1 : Exécuter la vérification dynamique sous R

**Fichiers :** aucun (résultats vers le rapport).
**Produit :** sorties de `R CMD check`, `testthat`, `covr`, `lintr` consignées.

- [ ] **Étape 1 :** `Rscript -e 'testthat::test_local()` → compiler les succès/échecs.
- [ ] **Étape 2 :** `R CMD check` sur le tarball construit → WARNING/NOTE/ERROR.
- [ ] **Étape 3 :** `covr::package_coverage()` → couverture par fichier.
- [ ] **Étape 4 :** `lintr::lint_package()` → lints par fichier.
- [ ] **Étape 5 :** Vérifier les cas à risque listés en Focus (data_2d != "NA", division par zéro, séquence seule).

### Tâche 2 : Rédiger le rapport complet

**Fichiers :**
- Créer : `review/code-review-2026-11-24.md`

**Produit :** rapport final avec sections validées (résumé, méthodologie, code mort, redondance, qualité, tests, docs, recommandations, priorités).

- [ ] **Étape 1 :** rédiger résumé exécutif + méthodologie (statique + dynamique, limites).
- [ ] **Étape 2 :** section code mort (ex. `annotations` dans `annotation()`, `nom_sequence` inutilisé, `test-fonction_name.R`, `e <- simpleMessage(...)`, doublons `rda`/`RData`).
- [ ] **Étape 3 :** section redondance (matching ppm dupliqué entre `annotation()` et `duplicates()`, 5 blocs quasi identiques dans `annotation_rmn2d_all()`, vignettes dupliquées).
- [ ] **Étape 4 :** section qualité de code (effets de bord `options(max.print=...)`, `rbind` en boucle, indices de colonnes magiques, mélange FR/EN, `viridis()` redondant avec viridisLite).
- [ ] **Étape 5 :** section tests (qualité, couverture mesurée, test placebo, lacunes).
- [ ] **Étape 6 :** section documentation (incohérences `dec`, `inst/"extdata"` dans exemple, typos, arguments morts).
- [ ] **Étape 7 :** recommandations de génie logiciel (CI, lintr, covr, pkgdown, structuration, etc.) + priorisation.
- [ ] **Étape 8 :** auto-vérification : chaque constat a fichier+line ou sortie R ; relire en français.

### Tâche 3 : Vérification finale

- [ ] **Étape 1 :** relire le rapport comme un tier (un constat mal sourcé ? une assertion sans preuve ?).
- [ ] **Étape 2 :** présenter le résumé à l'utilisateur.
