# Revue de code du package R `barsa` — 2026-11-24

**Package :** `barsa` v0.1.0 — « Bi-dimensionAl nmR Spectra Annotation »
**État revu :** branche `review_by_my_skill`, commit `f3727f3`
**Date de la revue :** 2026-11-24
**Nature :** rapport seul — aucun fichier de code modifié.

---

## 1. Résumé exécutif

Le package `barsa` est en très bon état général pour une version 0.1.0 :

- **Suite de tests :** 1 637 assertions **PASS / 0 FAIL / 0 WARN / 0 SKIP**, aucune assertion placebo, aucune échec.
- **`R CMD check --as-cran --no-manual` (vignettes construites) :** **0 ERROR**, 2 WARNING et 3 NOTE, **tous liés à l'environnement ou à des artefacts de build** (locale `LC_CTYPE` non disponible, `qpdf` absent, horodatage futur non vérifiable, URL vide générée par le dropdown `code_folding` des vignettes HTML, champ `Author` manuel en désaccord avec `Authors@R`). Aucun warning de code.
- **Couverture (`covr`) :** **96,1 %** globale par lignes ; les lignes non couvertes sont essentiellement des branches `stop()` de validation d'entrées et la reconstruction de facteurs dans `duplicates()`.
- **`lintr` :** **97 lints**, tous de *style* (0 erreur logique) : 54 longueur de ligne, 25 indentation, 7 code commenté, 5 espaces en fin de ligne, 5 noms d'objets en camelCase, 1 ligne vide finale.
- **Focus (cas à risque) :** les 5 cas du cahier des charges sont **fonctionnels** dans leur usage normal ; deux points exigent une attention documentaire/code (sentinelle chaîne `"NA"`, défaut `dec` documenté différemment du code).

La revue confirme que la quasi-totalité des défauts identifiés dans le plan de revue (code mort `annotations`, `options(max.print=…)`, `test-fonction_name.R`, `e <- simpleMessage(...)`, doublons `rda`/`RData`, `viridis()` redondant, `rbind` en boucle, indices de colonnes magiques dans `annotation()`) **ont été corrigés avant cette revue** (commits de correctifs `9409b08` → `f3727f3` de `review_by_my_skill`). Les constats restants sont de faible gravité et sont détaillés ci-dessous, avec des recommandations priorisées.

---

## 2. Méthodologie

### 2.1 Périmètre effectif (décision utilisateur)

Le plan de revue (2026-11-24-code-review-barsa.md) spécifiait un périmètre littéral : branche `review_by_superpower` (= master `f927434`), état d'origine **avant** les correctifs. Interrogé, l'utilisateur a choisi de revoir le **commit `f3727f3`** (HEAD réel de `review_by_my_skill`, code corrigé). Ce rapport analyse donc le code **dans son état corrigé** ; lorsque le plan listait un défaut qui n'existe plus, il est mentionné comme « corrigé » avec le commit correspondant.

### 2.2 Analyse statique (manuelle)

Lecture ligne à ligne de tous les fichiers de code :

- `R/` : `annotation.R`, `annotation_graph.R`, `annotation_rmn2d_all.R`, `annotation_rmn2d_one.R`, `data_read.R`, `duplicates.R`, `get_reference_database.R`, `sysdata.rda`.
- `tests/testthat/` : 8 fichiers, 1 179 lignes.
- `man/` : 7 fichiers `.Rd` (générés par roxygen2 8.1.1).
- `vignettes/` : `barsa.Rmd`, `barsa_multiple_sequences.Rmd`, `barsa.bib`.
- `DESCRIPTION`, `NAMESPACE`, `inst/extdata/` (9 CSV).

### 2.3 Analyse dynamique (exécutée)

Environnement : R 4.5.2 (2025-10-31), testthat 3.3.2, covr 4.0.0, lintr 3.3.0.1, roxygen2 8.1.1, bibliothèque `/tmp/opencode/rlib`.

| Vérification | Commande | Résultat |
|---|---|---|
| Tests | `testthat::test_local()` | **PASS 1637 / FAIL 0 / WARN 0 / SKIP 0** |
| Build + check | `R CMD build` puis `R CMD check --as-cran --no-manual` (tarball) | **0 ERROR, 2 WARNING, 3 NOTE** |
| Couverture | `covr::package_coverage()` | **96,08 %** |
| Lint | `lintr::lint_package()` | **97 lints** (style uniquement) |
| Focus | scripts `focus-check{2,3}.R` sous `pkgload::load_all()` | voir § 2.4 |

### 2.4 Focus — vérification des cas à risque (tous exécutés sous `pkgload::load_all("/workspace")`)

1. **Séquence seule vs plusieurs (`annotation_rmn2d_all`)** — vériﬁé : une seule séquence (`cosy = 1`) → `names = c("COSY","combination")`, `combination` = data.frame **0×0** (vide), noms d'éléments cohérents. Deux séquences (`cosy + hmbc`) → `names = c("COSY","HMBC","combination")`, `combination` = 1 ligne après `by = "Metabolite"`. ✔
2. **Donnée vide / aucune annotation** — `annotation_graph` sur données vides avec colonnes requises → **`NULL` sans erreur**. `annotation_rmn2d_one` sans correspondance → `assigned_peak` 0 ligne, `graph_annotations = NULL`, retour structuré (liste à 3 noms). Entrées sans colonne requise → erreur claire « 'raw_data' must contain a column named 'F2.ppm' ». ✔
3. **`data_2d != "NA"`** — la comparaison `list(data.frames, "NA", …) != "NA"` retourne bien un `logical` par élément (`R/annotation_rmn2d_all.R:213`), le filtrage fonctionne dans les cas testés. **Vulnérabilité de lisibilité, pas de bug observé** : sentinelle magique « chaîne `NA` » pour des data.frames, voir constat Q-06.
4. **Division par zéro (bdd interne de taille 0)** — une bdd de référence vide (liste de métabolites à 0 pic) → `annotation()` retourne un data.frame **0 ligne** sans score `Inf`/`NaN` (aucune paire ne matche, la division `n_matched / nb_peaks_metabolite`, `R/annotation.R:113`, n'est jamais effectuée). ✔
5. **Défaut `dec` de `read_csv_file`** — vérifié dynamiquement : un fichier `1,5;2,7` est lu avec `b = 2.7` → le défaut **effectif** est `dec = ","` (`R/data_read.R:34`). **La documentation (`R/data_read.R:9`, `man/read_csv_file.Rd:14`) affirme « Default is "." » : incohérence doc/code réelle**, voir constat D-01.

### 2.5 Limites de la revue

- Pas de CI exécutée dans le sandbox (le workflow `.github/workflows/R-CMD-check.yaml` existe mais n'a pas pu être déclenché).
- `R CMD check` avec `--no-manual` : le manuel LaTeX n'a pas été compilé (la WARNING `qpdf` et la NOTE d'horodatage sont des artefacts d'environnement, pas du package).
- La comparaison du périmètre historique (état pré-correctifs) repose sur les commits de `git log f927434..HEAD` ; l'état exact de `review_by_superpower` n'a pas été inspecté ligne à ligne (hors périmètre choisi par l'utilisateur).

---

## 3. Code mort

Le plan listait 5 candidats de code mort ; 4 sont **corrigés** à `f3727f3` (vérifiés absents), `nom_sequence` reste un paramètre non utilisé dans `annotation()` (voir D-04), et la revue a détecté une relique supplémentaire.

| Constat | Statut | Preuve |
|---|---|---|
| Variable `annotations` inutile dans `annotation()` | **Corrigé** | commit `9409b08` ; `R/annotation.R:66` utilise désormais `annotated_ppm` (accumulateur local au lieu de la variable globale dupliquée) |
| `e <- simpleMessage(...)` | **Corrigé** | absent du code ; `grep -rn "simpleMessage" R/` → 0 résultat |
| `test-fonction_name.R` (test placebo) | **Corrigé** | commit `499aa40` ; fichier supprimé des tests |
| Doublons `rda`/`RData` | **Corrigé** | commit `fa5a975` ; `R/sysdata.rda` est la seule donnée interne, `inst/extdata` ne contient que les CSV cités par les vignettes |
| `nom_sequence` jamais utilisé dans le corps de `annotation()` | **Présent** | `R/annotation.R:36-138` : paramètre documenté (lignes 13-14) mais absent du corps — voir D-04 |
| **« instruction miroir » `w6`** | **Présent** | `R/annotation_rmn2d_one.R:116` : l'expression isolée `w6` (suite de `w6 <- which(tf6)` ligne 115) est une instruction **sans effet**, reliquat de session de debug |

**C-01 — `R/annotation_rmn2d_one.R:116` : instruction isolée `w6` sans effet.** Après `w6 <- which(tf6)` (ligne 115), la ligne 116 se réduit à l'expression `w6` seule : elle n'assigne rien et son résultat est jeté. Reliquat de mise au point. *Gravité : très faible* (aucun effet sur le comportement), à supprimer pour la lisibilité.

---

## 4. Redondance

| Constat | Statut | Preuve |
|---|---|---|
| Doublons `rda`/`RData` dans le package | **Corrigé** | commit `fa5a975` |
| Fonction locale `viridis()` redondante avec `viridisLite` | **Corrigé** | commit `c7b5c33` : `annotation_graph.R:95` appelle `viridisLite::viridis(...)` directement |
| 5 blocs quasi identiques dans `annotation_rmn2d_all` | **Présent** | `R/annotation_rmn2d_all.R:126-207` (voir R-01) |
| Logique de fenêtre de tolérance dupliquée entre `annotation()` et `duplicates()` | **Présent** | `R/annotation.R:80-83` vs `R/duplicates.R:65-68` (voir R-02) |
| Vignettes dupliquées | **Évidenté** | les deux vignettes partagent le même en-tête YAML et le même « pipeline » de chargement (voir R-03) |

**R-01 — Cinq blocs quasi identiques dans `annotation_rmn2d_all.R`.** Les séquences COSY (126-140), HMBC (142-156), HSQC (158-173), JRES (175-190) et TOCSY (192-207) répètent strictement le même patron : `get_reference_database(...)` → `annotation_rmn2d_one(...)` → construction d'un data.frame `Metabolite`/`score_X` → `unique.data.frame()`. Seuls changent le nom de séquence, la variable et la tolérance `ppm2` (COSY/TOCSY utilisent `ppm1_tol`, lignes 132 et 198 ; HMBC/HSQC utilisent `ppm2_tol_c`, lignes 148 et 164). Une refactorisation en une fonction interne « annotate_sequence(flag, matrice, bdd, seq_name, tol2) » réduirait ~80 lignes et le risque de divergence future. *Gravité : moyenne.* NB : c'est aussi la source de la redondance camelCase détectée par lintr (Q-03).

**R-02 — Fenêtre de tolérance dupliquée.** `annotation()` (`R/annotation.R:80-83`) et `duplicates()` (`R/duplicates.R:65-68`) implémentent indépendamment la même condition géométrique `(ppm1 ± tol1) & (ppm2 ± tol2)`. Toute évolution de la définition de « contenue dans la fenêtre » doit être répercutée aux deux endroits. *Gravité : moyenne* — extraction d'un prédicat commun recommandée.

**R-03 — Vignettes qui se recouvrent.** `barsa_multiple_sequences.Rmd` reprend le chargement des données, la lecture `read_csv_file` et l'appel `annotation_rmn2d_all` de `barsa.Rmd` (ex. `vignettes/barsa_multiple_sequences.Rmd:192-206, 265-298`). La duplication de contenu est assumée (« use case ») mais le code de *setup* (chargement des pics, des bdd) gagnerait à être factorisé dans un chunk partagé. *Gravité : faible.*

---

## 5. Qualité de code

### 5.1 Effets de bord et comportements globaux

| Constat | Statut | Preuve |
|---|---|---|
| `options(max.print = …)` global | **Corrigé** | commit `7a32a0b`, `grep -rn "options(" R/` = 0 |
| Accumulation `rbind` en boucle | **Corrigé** | commits `9409b08` et `38a00be` : construction par `do.call(rbind, list)` (`R/annotation.R:133`, `R/duplicates.R:92,112`) |
| Indices de colonnes magiques | **En partie présent** | voir Q-01 |
| Mélange FR/EN dans le code | **Présent** | voir Q-02 |
| Noms d'objets camelCase | **Présent** | voir Q-03 |
| Typos | **Présent** | voir Q-04 |

**Q-01 — Indexation par position dans certains accès (`R/annotation_rmn2d_one.R:79, 82-85`, `R/annotation_graph.R:39-40`).** `liste_totale_2d_unicite <- assigned_peak_pairs[, 1:4]` (ligne 79) et les filtres `unicity_all[, 1]`/`[, 2]`, `metabolites_all_unicite[, 1]`/`[, 2]` (lignes 82-85) supposent l'ordre exact des colonnes `ppm1, ppm2, Metabolite, score` produit par `annotation()`. De même `annotation_graph` lit `annotated_data[, 1]` et `[, 2]` par position (alors que les autres colonnes sont accédées par nom, ligne 51-58). Une évolution de schéma dans `annotation()` casserait silencieusement ces chemins. *Gravité : faible à moyenne* — préférer `assigned_peak_pairs[["ppm1"]]` / `[["ppm2"]]`.

**Q-02 — Mélange FR/EN des commentaires.** Français dans `annotation_rmn2d_all.R` (« Initialization » ligne 109, « SCORE MOYEN (sans prise en compte valeurs manquantes) » ligne 229, « SUPPRESSION METABOLITE AVEC SCORE MOYEN < SEUIL » ligne 233, « CONCATENATION » ligne 209), et `duplicates.R:118` (« Ouputs »), anglais ailleurs. Les messages d'erreur sont en anglais (correct pour un package CRAN). *Gravité : très faible* — uniformiser les commentaires.

**Q-03 — Noms d'objets en camelCase (5 occurrences, détecté par lintr).** `BdDReference_COSY/HMBC/HSQC/JRES/TOCSY` dans `R/annotation_rmn2d_all.R:127,143,159,176,193`. Style incompatibles avec la convention `snake_case` du reste du fichier. *Gravité : très faible* (c'est aussi la convention des variables internes de bdd documentées dans `R/get_reference_database.R:22-26`). Conséquence de la factorisation R-01 (disparaît si les blocs sont unifiés).

**Q-04 — Typos et commentaires fautifs.**
- `R/annotation_rmn2d_all.R:1` : « **Funtion** » (fonction) dans le commentaire en tête.
- `R/annotation_rmn2d_all.R:8` : « 2D NMR **sprectra** » (spectra).
- `R/annotation_rmn2d_all.R:39` : « boolean indicating if duplicates pairs **shold** be remove » (should, et de plus `unicite` n'est pas un booléen mais `"NO"/"YES"`, voir D-02).
- `R/annotation_graph.R:11` : « **characer** string » (character).
- `R/data_read.R:8` : « column **sepator** » (separator).
- `R/annotation_rmn2d_one.R:107` : « pairs and **compound's's** names ».
- `R/data_read.R:4` : « pairs of peaks generated by one 2D NMR pulse sequence (COSY, HMBC, **HSCQ**, …) » (HSQC).

*Gravité : très faible* — à corriger au fil de l'eau (les typos de la documentation roxygen sont visibles dans les pages `man/`).

**Q-05 — `R/annotation_graph.R:78-81` : bornes d'axes redondantes.** `max_x <- max(round(max(ppm1)) + 0.5, round(max(ppm1)))` — le second opérande est toujours ≤ au premier ; la valeur effective est systématiquement `round(max(ppm1)) + 0.5`. Idem `max_y`. Le calcul peut être simplifié. *Gravité : très faible* ; comportement inchangé.

**Q-06 — Sentinelle chaîne `"NA"` pour marquer les séquences inactives (`R/annotation_rmn2d_all.R:116-120, 212-214`).** `data_cosy <- data.frame()` … puis `data_2d <- list(data_cosy, …)` initialisé avec 5 valeurs `"NA"` (chaîne) pour les expériences non demandées, et filtré par `which((data_2d != "NA"))` (ligne 213). Fonctionnellement vérifié (§ 2.4, Focus 3) : la comparaison liste/chaîne produit bien un `logical` par élément et le filtrage isole les expériences actives. Mais le mélange de types (data.frames vs chaîne `"NA"`) dans une même liste est fragile à maintenir — si une future évolution remplaçait la chaîne par une valeur différente, ou si un data.frame contenait réellement la valeur `"NA"`, le test se comporterait différemment sans erreur. Voir recommandation SE-4. *Gravité : faible* (lisibilité / robustesse).

---

## 6. Tests

### 6.1 Résultats exécutés

- **1 637 PASS / 0 FAIL / 0 WARN / 0 SKIP** (`testthat::test_local()`, reporter summary puis progress) — logs `task-1-tests.log`.
- **8 fichiers** de test : `BdDReference`, `annotation`, `annotation_graph`, `annotation_rmn2d_all`, `annotation_rmn2d_one`, `duplicates`, `get_reference_database`, `read_csv_file` (1 179 lignes, ~144 `expect_...`).

### 6.2 Couverture mesurée (`covr::package_coverage()`)

| Fichier | Couverture |
|---|---|
| `R/data_read.R` | 100 % |
| `R/get_reference_database.R` | 100 % |
| `R/annotation_rmn2d_all.R` | 100 % |
| `R/annotation.R` | 96,15 % |
| `R/annotation_rmn2d_one.R` | 98,51 % |
| `R/annotation_graph.R` | 89,13 % |
| `R/duplicates.R` | 87,76 % |
| **Total** | **96,08 %** |

**Lignes non couvertes (valeur = 0) :**

| Fichier | Ligne | Contenu |
|---|---|---|
| `R/annotation.R` | 44, 50 | `stop("Column 'F1.ppm' is missing…")`, `stop("'bdd_standards' must be a named list")` |
| `R/annotation_graph.R` | 42, 45, 48, 56-57 | tous les `stop()` de validation des colonnes d'entrée |
| `R/annotation_rmn2d_one.R` | 53 | `stop("'bdd_standards' must be a list")` |
| `R/duplicates.R` | 98-103 | reconstruction des niveaux de facteur de `nom_metabolite` |

**T-01 — Branches d'erreur et branche factor non couvertes.** Les 14 lignes non couvertes se décomposent en : 8 lignes de branches `stop()` — 7 `stop` (`R/annotation.R:44,50` ; `R/annotation_graph.R:42,45,48,56` ; `R/annotation_rmn2d_one.R:53`) plus une ligne de continuation de message (`R/annotation_graph.R:57`) — et 6 lignes du chemin `duplicates.R:98-103` où `assigned_metabolite` (colonne 3) est un facteur. Couverture à 100 % atteignable en ajoutant des `expect_error(...)` et un cas où `assigned_peak_pairs[, 3]` est un `factor`. *Gravité : faible* — aucun chemin de calcul central n'est découvert ; gain de robustesse documentaire.

**T-02 — Qualité des tests : bon niveau.** Chaque fichier de code a son fichier de test (parité 1:1), les cas nominaux, les cas vides et plusieurs erreurs de validation sont couverts ; aucune assertion placebo (le test `testthat::test_local` n'affiche aucun skip/warning, et la suite complète est verte). Le « test d'API » est raisonnable pour v0.1.0.

**T-03 — Lacune mineure : défaut `dec`.** Le test `tests/testthat/test-read_csv_file.R` ne verrouille pas explicitement le **défaut** `dec = ","` (il teste des valeurs `dec` explicites). C'est le défaut qui a échappé à la réécriture documentaire (D-01) ; un `expect_equal(read_csv_file(f)$b, 2.7)` sans argument `dec` le protégerait.

---

## 7. Documentation

**D-01 — Défaut `dec` : documentation ≠ code (`R/data_read.R:9`, `man/read_csv_file.Rd:14`).** La doc roxygen et la page `.Rd` affirment « decimal separator. Default is **"."** » alors que le paramètre par défaut est `dec = ","` (`R/data_read.R:34`, `\usage` de `man/read_csv_file.Rd:7`). Vérifié dynamiquement (Focus 5) : le défaut réel est la virgule. C'est l'incohérence anticipée par le plan — elle porte désormais sur la **documentation** (le code est corrigé). *Gravité : moyenne* (un utilisateur français lisant la doc utilisera `dec = "."` par défaut et obtiendra un parsing erroné des décimales en virgule).

**D-02 — `unicite` décrit comme booléen (`R/annotation_rmn2d_all.R:39`).** « boolean indicating if duplicates pairs should be remove » alors que le paramètre attend `"NO"`/`"YES"` (validé `R/annotation_rmn2d_one.R:55-57`). Même typo « shold ». *Gravité : très faible*.

**D-03 — `annotation_graph` : retour `NULL` non documenté.** `R/annotation_graph.R:38-98` ne retourne un objet graphique que si `nrow(annotated_data) > 0` (ligne 75-97) ; sinon la fonction rend `NULL` implicitement (comportement vérifié en Focus 2). La roxygen (`@returns an object from the ggplot2 library`, ligne 14) ne mentionne pas le cas `NULL`. *Gravité : très faible*.

**D-04 — `annotation()` : nom_sequence jamais utilisé dans le corps.** Le paramètre `nom_sequence` est documenté (lignes 13-14) et transmis, mais n'apparaît pas dans le corps de la fonction (lignes 36-138) : la recherche est purement géométrique. Paramètre « mort » du point de vue du calcul — à documenter comme réservé ou à retirer de la signature. *Gravité : très faible* (c'est un choix d'API : `duplicates()` et `annotation_rmn2d_one()` ont le même trait).

**D-05 — NOTE « URL vide » dans les vignettes.** `R CMD check` signale une URL vide générée dans `inst/doc/barsa.html` et `inst/doc/barsa_multiple_sequences.html`. Origine probable : l'option YAML `code_folding: show` (`vignettes/barsa.Rmd:15`, `vignettes/barsa_multiple_sequences.Rmd:15`) qui produit le bouton « Code » avec un lien vide. *Gravité : faible* — retire le défaut de la NOTE si `code_folding` est supprimé ou l'URL corrigée.

**D-06 — DESCRIPTION : champ `Author` manuel vs `Authors@R` (NOTE).** `R CMD check` : « Author field differs from that derived from Authors@R ». Le champ manuel `Author` (`DESCRIPTION:9-10`) liste `Cecile Canlet [ctb], Coline Gardou [aut], Marie Tremblay Franco [aut, cre]` alors que `Authors@R` (`DESCRIPTION:4-8`) définit un ordre différent (Gardou, puis Tremblay Franco, puis Canlet). *Gravité : faible* — supprimer le champ `Author` manuel (roxygen2 le régénère).

**D-07 — Documentation Rd globale cohérente.** `checking for code/documentation mismatches ... OK`, `Rd contents OK`, tous les `@param`/`@return` documentés ; les pages `.Rd` sont bien générées. Les exemples `\dontrun` sont sains (pas de référence cassée à `inst/extdata` par chemin inventé — les vignettes utilisent `system.file("extdata", …, package = "barsa")`, ex. `vignettes/barsa.Rmd:204`).

---

## 8. Recommandations de génie logiciel

Regroupées par priorité d'effort/bénéfice (détail dans § 9) :

1. **SE-1 (Moyen) — Corriger la documentation `dec` (D-01)** : `R/data_read.R:9` et regénérer `man/read_csv_file.Rd`. Ajouter un test de non-régression sur le défaut (T-03).
2. **SE-2 (Moyen) — Supprimer les 14 lignes mortes/non couvertes** : retirer l'instruction `w6` (`annotation_rmn2d_one.R:116`), ajouter des `expect_error` pour les 7 `stop()` non couverts et un test de la branche facteur (`R/duplicates.R:97-104`, lignes non couvertes 98-103). Couverture → ~99-100 %.
3. **SE-3 (Faible–Moyen) — Factoriser les 5 blocs de séquence de `annotation_rmn2d_all` (R-01)** ; la redondance disparaît par construction, ainsi que le camelCase Q-03.
4. **SE-4 (Faible) — Remplacer la sentinelle `"NA"` (Q-06/Focus 3)** : la liste `data_2d` mixte (data.frames + chaîne `"NA"`) à `R/annotation_rmn2d_all.R:116-120, 212-214` fonctionne mais repose sur une comparaison `!=` liste/chaîne fragile à lire. Préférer garder les data.frames vides dans la liste et filtrer par longueur (`lengths(data_2d) > 0` ou par `length(which_sequence)`), ce qui est plus explicite et supprime le cas de mélange de types.
5. **SE-5 (Faible) — Uniformiser FR/EN et typos (Q-02, Q-04)** au fil de l'eau.
6. **SE-6 (Faible) — Accéder aux colonnes par nom (Q-01)** pour les chemins `[, 1:4]`/`[, 1]`/`[, 2]` de `annotation_rmn2d_one.R` et `annotation_graph.R`.
7. **SE-7 (Faible) — Vignettes** : peut-être retirer `code_folding: show` (D-05) et factoriser le chunk de setup partagé (R-03).
8. **SE-8 (Faible) — `DESCRIPTION`** : retirer le champ `Author` manuel (D-06).
9. **SE-9 (Stratégique) — CI existante à compléter** : le workflow `.github/workflows/R-CMD-check.yaml` (commit `c114fca`) couvre `R CMD check` (`.github/workflows/R-CMD-check.yaml:46-57`, matrice `macos/windows/ubuntu` × `release/devel/4.4`) et la couverture `covr` + Codecov (`:59-95`), mais **n'inclut pas `lintr`** ni un job `testthat` explicite (les tests sont exercés via `covr`). Recommandation : ajouter une étape `lintr::lint_package()` (ou `r-lib/actions` + job `pkgdown`) et vérifier que le job `push` est déclenché sur `main/master` et les PR (`:3-7`). La contrainte `Config/testthat/edition: 3` est bien en place.
10. **SE-10 (Stratégique) — pkgdown / site de référence** quand l'API stabilisera (bonus de visibilité pour un package dont le public est un laboratoire).
11. **SE-11 — Revoir le contrat `combination` pour une séquence seule** : comportement vérifié correct (data.frame vide + noms cohérents) ; le documenter dans `@return` de `annotation_rmn2d_all` pour que les utilisateurs sachent que `combination` n'est rempli que lorsque ≥ 2 expériences sont demandées (`R/annotation_rmn2d_all.R:219`).

---

## 9. Priorités

| # | Constat | Gravité | Effort | Recommandation |
|---|---|---|---|---|
| 1 | D-01 — défaut `dec` documenté faux | **Moyenne** | Très faible | SE-1 : corriger doc + test (bloquant pour le CRAN à moyen terme) |
| 2 | T-01 — 14 lignes non couvertes (7 `stop` + 1 continuation + 6 lignes branche facteur) | Faible | Faible | SE-2 : `expect_error` + test facteur → ~100 % |
| 3 | Q-06/Focus 3 — sentinelle `"NA"` fragile à lire | Faible | Faible | SE-4 : filtrer par longueur plutôt que `!= "NA"` |
| 4 | R-01 + Q-03 — 5 blocs dupliqués + camelCase | Moyenne | Moyen | SE-3 : factoriser `annotate_sequence()` |
| 5 | R-02 — tolérance dupliquée annotation/duplicates | Moyenne | Moyen | prédicat commun à extraire |
| 6 | Q-01 — indices de colonnes magiques | Faible | Faible | SE-6 : accès par nom |
| 7 | D-05, D-06 — NOTE URL vide, champ Author | Faible | Très faible | SE-7/SE-8 (nettoie la NOTE) |
| 8 | Q-02, Q-04 — FR/EN, typos | Très faible | Très faible | SE-5, au fil de l'eau |
| 9 | Q-05, D-02, D-03, D-04, C-01 | Négligeable | Très faible | correction littérale (`w6` ligne 116, typos, doc `NULL`) |

**Bilan** : le package est publiable en l'état du point de vue fonctionnel (0 ERROR, suite verte, couverture 96 %). La seule incohérence qui doit être traitée **avant diffusion** est D-01 (doc du défaut `dec`) ; tout le reste est de la dette de qualité de faible gravité, traitable en une session TDD courte.

---

*Rapport produit dans le cadre du plan `2026-11-24-code-review-barsa.md` — périmètre commit `f3727f3` (choix utilisateur). Vérifications exécutées, pas supposées.*
