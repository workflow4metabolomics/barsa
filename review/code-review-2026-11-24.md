# Revue de code — package R `barsa` (v0.1.0)

**Date :** 24 novembre 2026
**Branche revue :** `review_by_superpower` (identique à `master`, commit `f927434`)
**Portée :** code, tests, documentation (`R/`, `tests/`, `man/`, `vignettes/`, `DESCRIPTION`, `NAMESPACE`, `inst/extdata`)
**Livrable :** rapport seul — **aucune modification de code n'a été apportée.**

**Statut d'implémentation (mise à jour après revue) :** **Lots 1+2 appliqués** sur `review_by_superpower` — commits `cbefdfa` (code mort, R3), `3adff01` (max.print, R5), `5ba88d2` (doc `dec`, R6), `bb4e258` (sentinel C3), `c6e58d2` (mono-séquence C1), puis commit doc + statut des constats (HEAD). Suite complète : 1661 expectations, 0 failed ; covr 99,44 % ; `R CMD check --no-manual` : 0 ERROR, 0 NOTE, 1 WARNING (locale sandbox, environnemental). Les constats cochés ✅ ci-dessous sont corrigés ; les sous-points non traités (hors périmètre Lots 1+2) sont marqués **→ Deferred**.

---

## 1. Résumé exécutif

Le package `barsa` est structurellement sain : il se charge, s'installe, et **tous ses tests passent** (60 expectations, 0 échec). La couverture de code mesurée par `covr` est **excellente : 99,73 %** (≥ 97,6 % sur chaque fichier). `R CMD check` ne remonte **aucune erreur** ; les seuls avertissements/NOTE sont environnementaux ou cosmétiques.

La revue identifie néanmoins plusieurs points qui méritent correction, classés par impact :

| # | Type | Constat | Sévérité |
|---|------|---------|----------|
| C1 | **Comportement** | `annotation_rmn2d_all()` : en usage mono-séquence, l'élément `combination` est **toujours vide** (0×0), comportement testé mais **jamais documenté** | Élevée | ✅ corrigé (Lot 2, Task 5) |
| C2 | **Robustesse** | `options(max.print = 999999999)` jamais restauré → effet de bord global sur la session utilisateur | Élevée | ✅ corrigé (Lot 1, Task 2) |
| C3 | **Robustesse** | Comparaison `data_2d != "NA"` (sentinel chaîne) fragile et opaque | Moyenne | ✅ corrigé (Lot 2, Task 4) — filtrage par drapeaux booléens |
| C4 | **Code mort** | `annotations` accumulée jamais retournée ; `e <- simpleMessage(...)` inutile ; paramètre `nom_sequence` mort dans `annotation()` ; code commenté (`# cat(...)`) ; test placebo `2*2==4` | Moyenne | ✅ partiel (Lot 1, Task 1) : `annotations`, `e`, code commenté et test placebo supprimés ; `nom_sequence` inutilisé → **Deferred** (Lot 3+) |
| C5 | **Redondance** | Logique de matching ppm dupliquée entre `annotation()` et `duplicates()` ; 5 blocs quasi identiques dans `annotation_rmn2d_all()` ; données dupliquées `*.rda`/`*.RData` ; `viridis()` maison vs `viridisLite` | Moyenne |
| C6 | **Doc** | `dec` documenté « . » mais codé « , » ; exemple `system.file(inst/"extdata", ...)` syntaxiquement invalide ; options viridis F/G/H documentées mais non implémentées | Moyenne | ✅ partiel (Lot 1, Task 3) : `dec` aligné sur `,` (roxygen, `man/`, vignettes). Exemple invalide + viridis F/G/H → **Deferred** (Lot 4) |
| C7 | **Tests** | `tests/testthat/test-fonction_name.R` = placebo à supprimer ; comportement mono-séquence *codé* dans un test (absent de la doc) ; quelques cas limites non couverts | Faible | ✅ partiel (Lots 1+2) : placebo supprimé ; test mono mis à jour + doc `@return`/vignette. Cas limites → **Deferred** (R4, Lot 3) |
| C8 | **Hygiene** | `get_reference_database()` appelée avec l'objet interne en 2ᵉ argument (court-circuit du `switch`) ; `Author` dupliqué dans DESCRIPTION ; doublons de données | Faible |

Le code fonctionne, mais il accumule de la dette de conception qui rendra la maintenance et l'extension (nouvelle séquence, nouveau workflow) coûteuses.

---

## 2. Méthodologie et environnement

Revue **statique** de tous les fichiers, doublée d'une vérification **dynamique** sous R :

| Outil | Version / config | Exécuté |
|-------|------------------|---------|
| R / Rscript | 4.5.2 (Ubuntu 26.04) | ✓ |
| `testthat::test_local()` | édition 3 | ✓ — 60 expectations, 0 échec, 0 skipped |
| `covr::package_coverage(type = "tests")` | — | ✓ — **99,73 %** |
| `R CMD check --no-manual` | sur le tarball construit | ✓ — 0 ERROR, 0 WARNING package |
| `R CMD check --as-cran --no-manual` | idem | ✓ — 2 WARNINGs / 4 NOTEs (environnementaux et cosmétiques, §2.1) |
| `lintr::lint_package()` | — | ✓ — **111 lints** (§2.2) |
| Sondes dynamiques ciblées | scripts `Rscript` ad hoc | ✓ (§4) |

### 2.1 Résultats `R CMD check` (récapitulatif)

Check standard (`--no-manual`) : **1 WARNING environnemental uniquement**, lié à la locale du bac à sable (`Sys.setlocale("LC_CTYPE", "en_US.UTF-8")` ne peut pas être honoré) — non imputable au package.

Check `--as-cran` (informations supplémentaires) :

- **2 WARNINGs** : le même problème de locale ; un WARNING `qpdf` (outil absent du bac à sable, requis pour le contrôle de réduction PDF).
- **4 NOTEs** :
  - `Author` field diffère de celui dérivé de `Authors@R` (champ dupliqué dans `DESCRIPTION`),
  - URLs « vides » détectées dans `inst/doc/barsa.html` et `inst/doc/barsa_multiple_sequences.html` (artefacts générés lors du rebuild des vignettes),
  - `unable to verify current time` (environnement — horloge du bac à sable),
  - répertoire top-level non standard `docs/` — **provoqué par mon propre dossier de plan de revue, supprimé depuis** ; plus rien ne reste non standard.

### 2.2 Résultats `lintr` (111 lints)

| Règle | Nb | Fichiers touchés |
|-------|----|------------------|
| `line_length_linter` (> 80 car.) | 39 | `R/annotation_rmn2d_all.R` (13), `R/annotation.R`, `R/annotation_graph.R` (Rd), `man/`, vignettes |
| `object_usage_linter` (global function/variable non visible) | 37 | surtout `R/annotation_graph.R` (ggplot2/stringr/viridis) et `R/annotation_rmn2d_all.R` — en partie des faux positifs `lintr` (`lint_package()` ne charge pas le package) |
| `indentation_linter` | 16 | `R/annotation_rmn2d_all.R` (alignement des appels), `R/annotation.R` |
| `commented_code_linter` | 8 | `R/annotation.R` (bloc tryCatch commenté) et autres |
| `trailing_whitespace_linter` | 5 | divers |
| `object_name_linter` (style) | 5 | BdD… variables internes |
| `trailing_blank_lines_linter` | 1 | — |

> Note : les `object_usage` sur les fonctions du package (`get_reference_database`, `annotation`, `gg*`, `viridis`) sont **des faux positifs** : `lintr::lint_package()` ne résout pas les symboles du namespace sans install. Les vrais constats statiques figurent en §3 et §4.

---

## 3. Constats par fichier

### 3.1 `R/annotation.R` — cœur du matching

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 39, 64-66 | **Code mort** : `annotations` est accumulée dans la boucle (`rbind` + `unique.data.frame`) mais **jamais utilisée en sortie**. Elle alourdit chaque itération O(n²) sans être retournée | Moyenne | Code mort / perf |
| 61 | **Code mort** : `e <- simpleMessage("end of file")` créé à chaque itération, jamais utilisé (le variable `e` ne sert à rien) | Faible | Code mort |
| 86-89 | **Code commenté** : bloc `#, error = function(e) { # cat("End of file \n") # }` désactivé → débarrasser ou restaurer | Faible | Code mort |
| 12-13, 35 | **Paramètre mort** : `nom_sequence` documenté mais **jamais référencé dans le corps**. Aucune branche ne s'en sert | Moyenne | Code mort |
| 58-60 | **Inefficace** : boucle `for (p in seq_along(matrice_complexe[, 1]))` avec `as.numeric(matrice_complexe[p, 3])` et `[p, 2]` **à chaque itération** ; index de colonnes magiques (2, 3) reposant sur le format du CSV | Faible | Perf / robustesse |
| 64-66, 83, 108 | `rbind()` (et `unique.data.frame`) dans les boucles → recopies quadratiques des data.frames | Faible | Perf |
| 115-122 | Retour « data.frame vide typé » si aucune paire — bonne pratique conservée | — | OK |
| 124 | Arrondi `round(..., 4)` des ppm — cohérent avec le test | — | OK |

### 3.2 `R/annotation_rmn2d_all.R` — workflow multi-séquences

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 83 | **`options(max.print = 999999999)` jamais restauré** : l'option est globale à la session ; elle n'est remise à sa valeur d'origine par aucun `on.exit()` ni à la fin de la fonction. Effet de bord pour l'utilisateur (conseil : `withr::local_options()` ou `old <- options(); on.exit(options(old))`) | Élevée | Effet de bord |
| 90-94 | **Sentinel chaîne `"NA"`** pour marquer les séquences inactives (au lieu de `NULL`/booléens). Fragile et trompeur | Moyenne | Robustesse |
| **100-181** | **5 blocs quasi identiques** (COSY, HMBC, HSQC, JRES, TOCSY) : même structure `if (xx == 1)` → `get_reference_database(...)`, `annotation_rmn2d_one(...)`, `data.frame(Metabolite = str_to_lower(...), score_XXX = ...)`, `unique.data.frame`. Cf. recommandation R1 (factorisation) | Moyenne | Redondance |
| 109-110, 125-127, 141-144, 159-162, 175-178 | Indentation/alignement irréguliers (détectés par `indentation_linter`) | Faible | Style |
| 186-188 | **Comparaison fragile** `which(data_2d != "NA")` : voir C3 et sondes §4.4 | Moyenne | Robustesse |
| 193-211 | Bloc « seule [multi]-expérience » : en mono-séquence `length(data_2d) >= 2` est faux → **`combination` reste vide**, cf. C1 | Élevée | Comportement |
| 204 | `apply(..., 1, mean_rm_na)` : une ligne entièrement NA sous `na.rm=TRUE` renvoie `NaN` (avec warning) — cas non traité explicitement | Faible | Robustesse |
| 2-4 | `mean_rm_na` : fonction triviale enveloppe de `round(mean(x, na.rm=TRUE), 4)` — utile mais sans commentaire de contrat | — | Info |
| 187, 219 | `result[c(which_sequence_na, 6)]` : réordonnance par positions magiques (1..5 = séquences, 6 = combination) — cassant dès qu'une séquence est ajoutée | Moyenne | Robustesse |

### 3.3 `R/annotation_rmn2d_one.R` — annotation mono-expérience

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 42 | **Exemple roxygen faux** : commente « Access to results » puis évoque `assigned_peak_pairs` qui **n'existe pas** dans le scope de l'exemple (le résultat est `annotation_cosy`) | Faible | Doc |
| 49-53 | Appel positionnel de `annotation()` alors que les arguments sont nommables — mélange positionnel/nommé | Faible | Style |
| 70-74 | `if (nrow(...) != 0 && nrow(...) != 0)` : imbrication de logique difficile à lire ; `unicity_all` non réassigné si la condition est fausse (comportement correct mais implicite) | Faible | Lisibilité |
| 76-82, 116 | boucle `for (g in seq_along(unicity_all[[1]]))` reconstruisant `unicity_nb_pairs_cor` par `rbind.data.frame` → O(n²) | Faible | Perf |
| 96-120 | Construction de `common_pairs_metabolites` avec `paste(..., sep = " ")` progressif et `data.frame()` cumulée — fragmentaire ; commentaire en français inégal | Faible | Lisibilité |
| 133-135 | `annotation_graph(raw_data = ..., annotated_data = ..., nom_sequence)` : **argument `nom_sequence` passé positionnellement** après deux arguments nommés | Faible | Style |
| 129 | Filtre `score >= seuil_score` : si `score` contient `NA`, la ligne disparaît silencieusement | Faible | Robustesse |

### 3.4 `R/duplicates.R` — détection des double-assignations

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 60-67 | **Logique de matching ppm dupliquée** avec `annotation()` (mêmes bornes `± tol`) → cf. R2 (factoriser en un helper `ppm_within_tolerance`) | Moyenne | Redondance |
| 51-101 | Double boucle imbriquée + `rbind`/`unique.data.frame` dans la double boucle → complexité très élevée sur données réelles | Moyenne | Perf |
| 94-100 | **Init/réinit manuelle de 6 data.frames à chaque itération** (`common_ppm <- data.frame()` …) — anti-pattern ; préférer accumuler dans des listes | Moyenne | Qualité |
| 104 | Retour `list(common_met_ppm_all_list, metabolites_all_unicite)` **sans noms** alors que la doc (`@return`) donne des noms — utiliser une liste nommée | Faible | Robustesse |
| 40-49 | 9 data.frames vides initialisés d'emblée, pour moitié inutiles | Faible | Code mort |

### 3.5 `R/get_reference_database.R` — accès aux bases internes

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 39 + 52 | **Contradiction** : `@export` **et** `@keywords internal`. La fonction est exportée (documentation publique) tout en étant marquée interne | Faible | Doc |
| 7-10, 29-31 | Texte `@description` dupliqué avec les `@details` — même contenu présenté deux fois | Faible | Doc |
| 54-57 | `bdd_standards` passé : retour immédiat si non NULL — c'est le mécanisme de substitution par base utilisateur, mais il est **court-circuité par les appels internes** (cf. §4.6) | Moyenne | Conception |
| 59 | `toupper(sequence)` : pas de validation du type (si numérique → erreur opaque) ; valeurs acceptées non documentées pour les alias | Faible | Robustesse |
| 63-67, sysdata | `BdDReference_COSY` etc. non déclarées comme globales (`utils::globalVariables` manquant) ; charges depuis `sysdata.rda` non documentées | Faible | Hygiene |

### 3.6 `R/viridis.R` — réécriture maison de viridis

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 35-64 | **Réimplémente `viridisLite::viridis`** (map + `colorRamp` + rgb) avec une API réduite. `viridisLite` est déjà en `Imports` — la fonction maison est redondante, sauf si une extension réelle est documentée | Moyenne | Redondance |
| 48-57 | **Seules les options A–E sont implémentées** ; `F` (rocket), `G` (mako), `H` (turbo) documentés aux lignes 23-25 mais **inconnus du `switch`** → warning « Option 'F' does not exist » (vérifié à l'exécution, §4.5) | Moyenne | Doc/code désynchronisés |
| 54-55 | Chaîne de warning coupée par un retour ligne dans le texte (`paste0(...)`) | Faible | Cosmétique |
| 18-26 | Description des options **sans rapport avec le propos** : « Reference Database for COSY correlation » à côté de `magma or A`… — contenu copié-collé non pertinent | Faible | Doc |

### 3.7 `R/annotation_graph.R` — sortie graphique (ggplot2)

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 30-35 | **Exemple roxygen syntaxiquement invalide** : `system.file(inst/"extdata", ...)` n'est pas du R valide (`inst/"extdata"` = multiplication). Coincé dans `\dontrun`, donc jamais exécuté — à corriger en `system.file("extdata", ...)` | Moyenne | Doc |
| 43-45 | Colonnes lues par **indices numériques** (`annotated_data[, 1]`, `[, 2]`) avec repli sur `"score"`/`"Metabolite"` sinon i=5/4 — fragile au format | Moyenne | Robustesse |
| 54-62 | `if (nom_sequence == "HSQC" || nom_sequence == "HMBC")` : **sensible à la casse** ; "hsqc" ne matche pas | Faible | Robustesse |
| 67-69 | `substr(..., 3, 5)` + `str_to_lower` sur le nom de métabolite — extraction d'abréviation magique (3 caractères à partir de la position 3) | Faible | Robustesse |
| 70-92 | **Retour implicite `NULL`** si `nrow(annotated_data) == 0` (aucun `return()` explicite, la valeur renvoyée est `sp` seulement dans le `if`). Type retour variable (`ggplot` ou `NULL`) non annoncé | Moyenne | Robustesse |
| 79-90 | Choix esthétiques mélangés avec la logique (seq des breaks, nudge, etc.) — acceptable mais à isoler | Faible | Lisibilité |

### 3.8 `R/data_read.R` — lecture CSV

| Ligne | Constat | Sévérité | Type |
|-------|---------|----------|------|
| 9 + 34 | **Incohérence `dec`** : paramètre documenté « Default is `.` » alors que le défaut codé est `","` (vérifié) — même erreur dans `man/read_csv_file.Rd` (ligne 13) et les vignettes (barsa.Rmd L194) | **Élevée** | Doc/contrat |
| 40-42 | Message `stop()` **cassé sur deux lignes** dans la chaîne → le message affiché contient un retour de ligne parasite | Faible | Cosmétique |
| 35-37 | Vérification `file.exists()` + `stop()` — bien ; mais message en anglais au milieu d'un code à commentaires français | Faible | Cohérence |
| 54 | Accolade fermante mal indentée (`}` seul décalé) | Faible | Style |
| 52-53 | `read.table(...)` sans `encoding` explicite | Faible | Robustesse |

### 3.9 `R/sysdata.rda` et données embarquées

- Les 5 bases `BdDReference_*` sont dans `sysdata.rda` (84 Ko) — chargement fin, conforme.
- **`tests/testthat/test-BdDReference.R` valide leur structure** (colonnes `ppm.dim1`/`ppm.dim2`) — bon réflexe.
- Les objets sont **non documentés** (pas de `R/data.R`) — à documenter via `utils::globalVariables` ou roxygen.

### 3.10 Tests

| Fichier | Commentaire |
|---------|-------------|
| `test-fonction_name.R` | **Test placebo** : `test_that("multiplication works") expect_equal(2*2, 4)` — vestige du squelette `testthat`, à **supprimer**. Nom de fichier « fonction_name » ne respecte pas la convention `test-<sujet>.R` | **Élevée** (hygiene) |
| `test-annotation.R` (183 l. / 9 tests) | Très bon : cas nominaux, tolérances, score, doublons, multi-métabolites, arrondi, NA, colonnes attendues. Couverture 100 % |
| `test-annotation_rmn2d_all.R` (203 l. / 6 tests) | Bien structuré : **mocks via `local_mocked_bindings`**, vérification des noms, fusion des scores, seuil strict `>`, usage mono-séquence. **Attention** : le test L111-136 *code* le comportement « combination vide en mono » sans référence à la doc (cf. C1) |
| `test-annotation_rmn2d_one.R` (216 l. / 8 tests) | Étoffé ; couverture 100 % |
| `test-duplicates.R` (130 l. / 5 tests) | Couverture 100 % |
| `test-annotation_graph.R` (133 l. / 6 tests) | Couverture 97,6 % — la fonction de tri des couleurs et les branches de repli ne sont pas toutes exercées |
| `test-viridis.R` (64 l. / 9 tests) | Teste les options A–E et les erreurs sur `begin/end/direction` ; **ne teste pas** F/G/H (qui warnent) |
| `test-read_csv_file.R` (97 l. / 7 tests) | Tests indices/`header` ; le défaut `dec` **réel** `,` y est-il testé en tant que défaut ? (à compléter) |
| `test-get_reference_database.R` (84 l. / 7 tests) | Bonne couverture incluant base utilisateur et séquence inconnue |
| `test-BdDReference.R` (24 l.) | Validation de structure des bases internes — très bien |

**Cas limites non couverts** (proposés en R4) : séquence inactive en position 1 avec deux actives ; `data_2d` vide (aucune séquence) ; ligne 100 % NA dans la fusion ; `annotation_graph()` sur données vides ; option viridis F/G/H.

---

## 4. Résultats dynamiques & vérifications des points sensibles

### 4.1 Tests (`testthat`)
```r
test_local()
# BdDReference: ........... ; annotation: ... ; annotation_graph: ... ; etc.
# == DONE ==  60 expectations, 0 failed, 0 skipped
```

### 4.2 Couverture (`covr`)
```
barsa Coverage: 99.73%
R/annotation_graph.R: 97.62%     R/annotation.R: 100.00%
R/annotation_rmn2d_all.R: 100.00 R/annotation_rmn2d_one.R: 100.00
R/data_read.R: 100.00            R/duplicates.R: 100.00
R/get_reference_database.R: 100 R/viridis.R: 100.00
```

### 4.3 C1 — `combination` vide en mono-séquence (bug fonctionnel confirmé) — ✅ corrigé (Task 5)
```r
load("inst/extdata/matrice_cosy.rda")
res <- annotation_rmn2d_all(cosy = 1, matrice_cosy = matrice_cosy, unicite = "YES")
names(res)                    # "COSY" "combination"
nrow(res$COSY$assigned_peak)  # 25     (des annotations existent !)
nrow(res$combination)         # 0      (vide)
```
→ Avec 2 séquences, `combination` est bien rempli (33 × 4). Le cas mono renvoie un `combination` **structurellement vide**. Comportement explicitement testé (test L135) mais **nulle part documenté** (la doc `@return` présente `combination` comme résultat général, et la vignette multi l'utilise). Décision à documenter ou corriger.

### 4.4 C3 — sémantique de `which(data_2d != "NA")` — ✅ corrigé (Task 4, filtrage par drapeaux)
Les éléments inactifs sont la **chaîne** `"NA"` ; les actifs sont des data.frames. La comparaison liste↔chaîne réduit chaque data.frame par une agrégation implicite :
```r
list(data.frame(Metabolite = c("nu", NA), score = c(0.7, 0.2)), "NA") != "NA"
# [1] TRUE FALSE      -> data.frame entier réduit à TRUE
```
Cela « marche » aujourd'hui, mais **le comportement repose sur la valeur littérale `"NA"`** : un data.frame contenant une vraie valeur `NA`, un métabolite nommé « NA », ou un data.frame de 0 lignes produit des réductions différentes (testé : un data.frame 0-ligne → TRUE). Tout refactor vers `NA` réel (logique) changerait silencieusement le filtrage. Recommandation : remplacer par un filtrage explicite (`!vapply(data_2d, is.null, logical(1))` ou un structure booléenne).

### 4.5 C6 — options viridis F/G/H incohérentes — → **Deferred** (Lot 4, hors Lots 1+2)
```r
viridis(3, option = "F")
# Warning: Option 'F' does not exist.\n Defaulting to 'viridis'.
```
Les lignes 23-25 de la doc les listent pourtant. (Confirmed.)

### 4.6 — Court-circuit de `get_reference_database()`
`annotation_rmn2d_all()` appelle `get_reference_database("cosy", BdDReference_COSY)` (L101, 117, …) : le 2ᵉ argument **n'est pas NULL** (objet sysdata), donc la fonction renvoie immédiatement `BdDReference_COSY` — le branche `switch()` interne n'est **jamais exercé** par le workflow réel, et l'utilisateur ne peut pas fournir sa base. Les deux intentions (API simple « par nom » + substitution utilisateur) sont mélangées. Vérifié dynamiquement.

### 4.7 — Effectifs `lintr` par fichier
`R/annotation_rmn2d_all.R: 37`, `R/annotation_graph.R: 13`, `R/get_reference_database.R: 8`, `R/annotation.R: 5`, `R/annotation_rmn2d_one.R: 5`, `tests/*: 24`, `vignettes: 17`, `R/data_read.R: 1`, `R/duplicates.R: 1`.

---

## 5. Autres fichiers & données

| Fichier | Constat |
|---------|---------|
| `inst/extdata/*.rda` vs `*.RData` | **Doublons exacts** (hash identiques vérifiés) : `annotated_data.rda` = `annotated_data.RData`, `raw_data.rda` = `raw_data.RData` → supprimer les `.RData` (seul `.rda` est utilisé) |
| `inst/extdata/matrice_*.rda` | Matrices d'exemple pour les 5 séquences + `urine_synthese_*.csv` + `sentinel_*_qc.csv` — utiles, cohérents |
| `inst/figures/` | 4 JPEG documentés dans les vignettes |
| `DESCRIPTION` | Correct dans l'ensemble ; **`Author` dupliqué** (NOTE `R CMD check`) ; `RoxygenNote: 7.3.3` alors que roxygen2 8.x installé (à régénérer) ; `LazyData: true` avec données internes |
| `NAMESPACE` | Généré par roxygen2 — cohérent avec `@export`. `viridis` et `annotation_graph` ne sont **pas exportés** (`man/` existe pourtant pour les deux) : pages jamais atteignables en minuscule `help(viridis)` ? (fonctions internes documentées) |
| `vignettes/barsa.Rmd`, `barsa_multiple_sequences.Rmd` | Riches et bien construites ; **erreur de documentation du défaut `dec`** (« ';' **and '.'** ») en L194/L188 ; large part de duplication entre les deux vignettes (intro, biblio, méthodes) |
| `NEWS.md` | Bien tenu (breaking changes documentés) — rareté à saluer |
| `dev/config_attachment.yaml` | Cohérent |
| `.Rbuildignore` / `.gitignore` | Corrects (excluent `dev`, `doc`, `Meta`, etc.) |
| `README*` | **Absent** — c'est une exigence CRAN et le point d'entrée pkgdown |

---

## 6. Recommandations de génie logiciel (priorisées)

### R1 — Factoriser les 5 blocs répétés de `annotation_rmn2d_all()`  *(Élevée)*
Construire une table de configuration `list(COSY = ..., HMBC = ...)` (+ tolérance `ppm2` propre, nom de colonne de score, BDD, booléen) et une boucle d'annotation unique. Rend l'ajout d'une 6ᵉ séquence trivial et réduit ~80 lignes dupliquées.

### R2 — Factoriser le matching ppm  *(Élevée)*
`annotation()` et `duplicates()` réimplémentent la même fenêtre de tolérance. Extraire un helper interne unique (ex. `ppm_in_window(ref, ppm, tol)`) testé unitairement, réutilisé par les deux.

### R3 — Supprimer le code mort  *(Moyenne)* — ✅ appliqué (Lot 1, Task 1)
- `annotations` (annotation.R:39,64-66) — le supprimer entièrement (amélioration O(n²) aussi). ✅
- `e <- simpleMessage(...)` + bloc tryCatch commenté (annotation.R:61,86-89). ✅
- Supprimer `nom_sequence` de `annotation()` **ou** l'utiliser (documenter que c'est un paramètre de contexte). → **Deferred** (Lot 3+).
- Supprimer `test-fonction_name.R`. ✅
- Supprimer les doublons `.RData`. ✅

### R4 — Renforcer les tests aux limites  *(Moyenne)*
- Séquence inactive en position 1 (queue du `which_sequence_na`), aucune séquence active (`data_2d` vide), ligne 100 % NA (rendu `NaN`), `annotation_graph()` sur données vides (retour `NULL`), options viridis F/G/H.
- Documenter **dans le code** le contrat du cas mono (l'assertion du test ne remplace pas une doc).

### R5 — Purger les effets de bord globaux  *(Moyenne)* — ✅ appliqué (Lot 1, Task 2)
Remplacer `options(max.print = ...)` par une restauration (`on.exit`) ou mieux, ne pas le toucher (les data.frames de sortie sont bornés). → restauration `old_max_print` + `on.exit` en place, test de non-régression ajouté.

### R6 — Aligner documentation ↔ code  *(Moyenne)* — ✅ partiel (Lot 1, Task 3)
- `read_csv_file()` : corriger le défaut documenté (`dec = ","`) dans roxygen, `man/read_csv_file.Rd` et les deux vignettes. ✅
- Corriger l'exemple `system.file(inst/"extdata", ...)` (annotation_graph.R L30-35). → **Deferred** (Lot 4).
- Supprimer/implémenter les options viridis F/G/H (doc vs code). → **Deferred** (Lot 4).
- Corriger l'exemple roxygen de `annotation_rmn2d_one()` (variable inexistante). → **Deferred** (Lot 4).

### R7 — Qualité & style  *(Moyenne)*
- **Amorcer `lintr` + formatage** : config `.lintr`, corriger les 111 lints (longueurs de ligne, indentation, trailing whitespace, code commenté). `styler::style_pkg()` en une passe réduit l'essentiel.
- Unifier le **mix FR/EN** (choisir l'anglais pour le code et les messages, ex. `ouputs` → `outputs`, `unicite` → `uniqueness`, `seuil_score` → `score_threshold` ou documenter les équivalents) — attention : renommage API = breaking change (à planifier en 1.0).
- Remplacer les indices de colonnes magiques par des noms (`colnames()`), et les positions de liste par des noms explicites.
- `get_reference_database()` : retirer le double argument court-circuité (ou documenter le contrat utilisateur vs interne), déclarer les variables globales (`utils::globalVariables`).
- Corriger le NOTE `Author` de DESCRIPTION (supprimer le champ `Author`/`Maintainer` redondant, laisser `Authors@R`).

### R8 — Données & assets  *(Faible)*
- Documenter les objets `BdDReference_*` (`R/data.R` ou tag `@name`).
- Supprimer les fichiers `.RData` dupliqués.
- Ajouter un `README.md` (badges : CI, coverage), condition nécessaire CRAN/pkgdown.

### R9 — Intégration continue & métriques  *(A venir, recommandé)*
- Ajouter un workflow GitHub Actions : `R-CMD-check` (CRAN-ish), `testthat` sur Linux/Windows/macOS, `lintr`, `covr` (push de rapport), éventuellement `pkgdown` publish. Le package est **immédiatement compatible** (tests reproductibles, `Config/testthat/edition: 3`) — c'est la plus grosse amélioration qualité/coût.
- Versionner la config `renv` si le référentiel CRAN/PeakForest doit être gelé.
- Réexaminer après refactor avec `R CMD check --as-cran` + `rhub` pour valider la conformité CRAN.

### R10 — Cohérence interne du package  *(Faible)*
- exporter ou non `annotation_graph`/`viridis` de façon délibérée (cf. `man/`).
- Mettre à jour `RoxygenNote` après régénération de la doc (aligner la version roxygen2 utilisée).

---

## 7. Plan de priorisation proposé

**Lot 1 — Correctifs à fort impact (faible risque)** — ✅ **appliqué** (commits `cbefdfa`, `3adff01`, `5ba88d2`)
1. Supprimer le code mort (R3) + le test placebo. ✅
2. Restaurer `options(max.print)` (R5). ✅
3. Aligner `dec` doc/code (R6) et l'exemple invalide. ✅ pour `dec` ; exemple invalide → **Deferred** (Lot 4).
4. Supprimer les doublons `.RData`. ✅

**Lot 2 — Clarté du contrat** — ✅ **appliqué** (commits `bb4e258`, `c6e58d2`)
5. Documenter (ou corriger) le comportement mono-séquence de `annotation_rmn2d_all()` (C1). ✅ corrigé (combination peuplé en mono).
6. Remplacer le sentinel `"NA"` par un filtrage explicite (C3). ✅

**Lot 3 — Refactoring structurel**
7. Factorisation des 5 blocs (R1) + helper ppm (R2).
8. Nettoyage `duplicates()` (listes au lieu de rbind en boucle) (R5/qualité).
9. Tests aux limites (R4).

**Lot 4 — Conformité et livraison**
10. `.lintr` + `styler` (R7), renommage FR→EN planifié (breaking), DESCRIPTION, README, CI/CD (R8-R9).

---

## 8. Notes

- **Rien n'a été modifié** : l'arbre git est resté propre pendant toute la revue (dépôt de plan de revue temporaire créé puis supprimé).
- Limite : la revue est statique + exécutable (R installé). Les bases de référence internes ne sont pas inspectées ligne à ligne (>= 5 bases × centaines de composés) ; leur validation structurelle par tests est jugée satisfaisante.
- Les comptes rendus bruts (`lints.txt`, `00check.log`) sont disponibles dans `/tmp/opencode/` pour re-productibilité (non versionnés).
