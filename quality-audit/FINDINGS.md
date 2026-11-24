# Quality Audit — barsa 0.1.0

Audit réalisé le 2026-11-24 contre `quality-checklist.md`. Aucun code n'a été modifié
pendant l'audit (Phase 1).

Vérifications faites : lecture de tout le code R, des tests, des vignettes, des docs,
du DESCRIPTION/NAMESPACE ; `R CMD build` + `R CMD check --as-cran` ; mesure de couverture
`covr` (99,4 %) ; benchmark `annotation()` ; essais ciblés de validation d'entrées.

## Points forts

- Tests complets, déterministes et isolés (99,4 % de lignes couvertes ; un seul
  fichier de test factice, cf. Q9). `R CMD check --as-cran` passe sans erreur.
- Erreurs utilisateur propres (`stop(..., call. = FALSE)`) dans
  `read_csv_file`, `get_reference_database`, `viridis`.
- Aucun secret dans le dépôt ; données de référence internes documentées.
- `NEWS.md` documente les breaking changes ; changelog récent reflète la vraie vie du code.
- Données et vignettes d'exemple présentes (`inst/extdata`, `inst/figures`).

## Constats

---

### Q1 · Error Handling & Robustness · High · Effet de bord global : `options(max.print)` mutée et jamais restaurée

- **Evidence:** `R/annotation_rmn2d_all.R:83` — `options(max.print = 999999999)`
  exécutée à chaque appel, jamais restaurée. Confirmé en session : après un appel,
  `getOption("max.print")` reste modifié (99999 → 999999999) pour toute la session R
  de l'utilisateur.
- **Impact:** l'API modifie durablement l'environnement global de l'utilisateur sans
  le prévenir — effet de bord imprévisible sur le reste de son code.
- **Options:** (a) supprimer l'appel, (b) le garder mais sauvegarder/restaurer avec
  `on.exit()`, (c) accepter tel quel.
- **Status:** fixed

---

### Q2 · Error Handling & Robustness · High · Absence de validation des entrées → erreurs cryptiques ou résultats vides silencieux

- **Evidence:** `R/annotation.R:35-36` — aucun contrôle du type de `bdd_standards`
  (list), des colonnes, ni des valeurs. Vérifié : `annotation(df, data.frame(...), "COSY")`
  → erreur cryptique `incorrect number of dimensions`. `annotation_rmn2d_all(cosy = 1,
  matrice_cosy = NULL)` et `annotation_rmn2d_all(cosy = 2, matrice_cosy = df)`
  retournent **silencieusement** un résultat vide (`combination` 0×0) au lieu d'une erreur.
- **Impact:** l'utilisateur ne sait pas que son appel est invalide ; erreurs
  inexploitables quand l'entrée est mal formée. Le contrat « colonnes nommées » est
  fragile (voir Q14).
- **Options:** (a) valider les arguments (types, flags 0/1, matrice non-NULL quand le
  flag est actif, colonnes attendues) avec `stop()` clairs, (b) uniquement documenter.
- **Status:** fixed

---

### Q3 · Performance · High · Algorithmes O(n²) par accumulation `rbind` dans les boucles

- **Evidence:** `R/annotation.R:64-66` et `R/annotation.R:83` (`rbind` dans une boucle
  imbriquée pics×métabolites) ; `R/duplicates.R:71-101` (double boucle + `rbind`) ;
  `R/annotation_rmn2d_one.R:77-82` (boucle + `rbind`). Benchmark vérifié :
  `annotation()` sur 2000 pics × 90 métabolites de la BdD interne = **296 s**.
- **Impact:** sur une matrice réaliste (des milliers à des dizaines de milliers de
  pics), l'annotation prend plusieurs minutes à plusieurs heures.
- **Options:** (a) construire les résultats sans `rbind` (pré-allocation ou listes de
  data.frames, appels vectorisés), (b) simplifier : `annotation()` collecte déjà tout
  puis déduplique — un `rbind` final unique suffit, (c) accepter la lenteur pour l'instant.
- **Status:** fixed

---

### Q4 · API & Contracts · Medium · Sémantique du seuil incohérente : `>=` vs `>`

- **Evidence:** `R/annotation_rmn2d_one.R:129` → `data_to_use$score >= seuil_score` ;
  `R/annotation_rmn2d_all.R:208-210` → `averageScore > seuil_score` (strict).
- **Impact:** le même `seuil_score` ne se comporte pas de la même manière selon la
  fonction ; les métabolites avec score exactement égal au seuil passent dans un cas
  et sont exclus dans l'autre.
- **Options:** (a) unifier sur `>=` (et documenter), (b) unifier sur `>`.
- **Status:** fixed

---

### Q5 · API & Contracts · Medium · Noms de paramètres incohérents entre fonctions publiques

- **Evidence:** `annotation_rmn2d_one` expose `ppm1_tol`, `ppm2_tol`
  (`R/annotation_rmn2d_one.R:44-46`) ; `annotation_rmn2d_all` expose `tol_ppm1`,
  `tol_ppm2_jres`, `tol_ppm2_c` (`R/annotation_rmn2d_all.R:77-79`). Les docs décrivent
  des booléens (`cosy`...) alors que les exemples passent `1`/`0`
  (`R/annotation_rmn2d_all.R:52-67`, vignette).
- **Impact:** contrat public incohérent, friction à l'usage et aux mises à jour.
- **Options:** (a) renommer (`tol_ppm1` → `ppm1_tol`, etc.) avec breaking change dans
  NEWS, (b) aliases dépréciés (`...=` deprecated), (c) accepter et documenter.
- **Status:** fixed

---

### Q6 · Architecture & Design · Medium · `get_reference_database` auto-contradictoire ; base utilisateur non câblée dans `annotation_rmn2d_all`

- **Evidence:** `R/get_reference_database.R:39` `@export` + `:52` `@keywords internal`
  (les deux à la fois). `R/annotation_rmn2d_all.R:101,117,133,150,167` appellent
  `get_reference_database(seq, BdDReference_*)` avec la base interne en 2e argument :
  la branche « base fournie par l'utilisateur » (paramètre `bdd_standards`) n'est donc
  **jamais** utilisée depuis `annotation_rmn2d_all`, qui n'offre aucun paramètre pour
  fournir sa propre base.
- **Impact:** fonctionnalité annoncée dans la doc (fournir sa propre base de référence)
  inaccessible via l'API combinée ; exposition publique d'une fonction déclarée interne.
- **Options:** (a) ajouter des paramètres `bdd_<sequence>` à `annotation_rmn2d_all`,
  (b) choisir export OU `@keywords internal`, (c) documenter la limitation.
- **Status:** fixed

---

### Q7 · Code Quality · Medium · Code mort dans `annotation()`

- **Evidence:** `R/annotation.R:39` (`annotations <- data.frame()`) et `:64-66`
  (accumulation `rbind` de `annotations`) : la variable n'est **jamais relue** ;
  `:61` `e <- simpleMessage("end of file")` inutilisée ; `:62-89` `tryCatch` sans
  handler d'erreur (l'ancien handler est commenté aux lignes 86-89).
- **Impact:** confusion, faux sentiment de gestion d'erreur, coût de recopie
  inutile dans une boucle (aggrave Q3).
- **Options:** (a) supprimer les variables mortes et le `tryCatch` vide, (b) garder
  en documentant.
- **Status:** fixed

---

### Q8 · Documentation · Medium · Pas de README ; vignettes inachevées et fautes

- **Evidence:** aucun `README.*` à la racine du dépôt. `vignettes/barsa_multiple_sequences.Rmd:183`
  « xx quality control samples from the SENTINEL ANR project are used... » inachevé ;
  `:358` phrase finale coupée. `vignettes/barsa.Rmd:87,99,120` figures « Figure x » ;
  fautes « chemical shits » (`barsa.Rmd:102`), « false postive » (`:152`),
  « profils/one the most » (`:64-65`).
- **Impact:** le critère « un clone frais s'installe à partir de la doc seule »
  n'est pas satisfait (pas de README) ; vignettes présentées à des utilisateurs finaux.
- **Options:** (a) créer un README (qu'est-ce, installation, exemple minimal, tests,
  données), (b) finir/corriger les vignettes, (c) ne rien faire.
- **Status:** fixed

---

### Q9 · Code Quality · Low · Test factice et fichier de test hors convention

- **Evidence:** `tests/testthat/test-fonction_name.R:1-3` — `expect_equal(2 * 2, 4)`,
  sans rapport avec le package ; nom de fichier français hors `test-<sujet>.R`.
- **Impact:** test sans valeur ; masque une « vraie » absence de test sur son sujet.
- **Options:** (a) supprimer le fichier, (b) le remplacer par un test utile sur le
  nommage des fonctions publiques.
- **Status:** fixed

---

### Q10 · Code Quality · Low · Réimplémentation locale de `viridisLite::viridis()` et doc détachée

- **Evidence:** `R/viridis.R:35-64` réimplémente (partiellement) `viridisLite::viridis()`
  alors que `viridisLite` est déjà importé (`DESCRIPTION:22`) ; description
  `R/viridis.R:17-25` recopiée/incohérente (« Reference Database for TOCSY correlations »
  répété à tort, texte qui parle de bases de données).
- **Impact:** code dupliqué à maintenir, risque de divergence avec l'implémentation
  officielle ; documentation trompeuse.
- **Options:** (a) utiliser `viridisLite::viridis()` directement et supprimer `viridis.R`,
  (b) garder mais corriger la doc.
- **Status:** fixed

---

### Q11 · Data & Persistence · Low · Fichiers de données dupliqués et non utilisés

- **Evidence:** `inst/extdata/annotated_data.rda` et `annotated_data.RData` sont
  identiques (963 o, vérifié via `identical()`) ; `raw_data.rda` et `raw_data.RData`
  identiques (2432 o) ; les `matrice_*.rda` ne sont référencés nulle part (seul
  `R/annotation_graph.R:30-38` les cite, dans un exemple roxygen déjà cassé).
- **Impact:** double maintenance des données d'exemple, taille du package inutile.
- **Options:** (a) supprimer les `.RData` et les `.rda` inutilisés, (b) garder une
  seule extension par fichier.
- **Status:** fixed

---

### Q12 · Dependencies & Build · Medium · Aucune CI, build non automatisé

- **Evidence:** pas de `.github/workflows`, pas de script d'intégration ; seul
  `R CMD check` manuel est possible (passé avec succès ici, 2 warnings d'environnement
  locale/qpdf, 2 NOTES). Couverture mesurée à 99,4 % mais rien ne l'exécute en CI.
- **Impact:** aucune protection contre les régressions ; aucun garde-fou au moment
  des PR/merges.
- **Options:** (a) ajouter GitHub Actions (R-CMD-check + covr + éventuellement
  pkgdown), (b) documenter un script de vérification local.
- **Status:** fixed

---

### Q13 · Dependencies & Build · Low · Hygiène d'empaquetage : dossiers de travail inclus dans le tarball

- **Evidence:** `R CMD check` remonte la NOTE « Found hidden files and directories:
  .opencode » ; `.Rbuildignore` ne couvre pas `.opencode`, `.superpowers`, `docs`,
  `review`, ni `quality-audit` (listages `R/build`.
- **Impact:** le tarball source contient des fichiers de travail, remarque en
  soumission CRAN, risque de fuite.
- **Options:** (a) compléter `.Rbuildignore` (et `.gitignore`), (b) retirer du dépôt.
- **Status:** fixed

---

### Q14 · API & Contracts · Medium · Colonnes adressées par position : contrat fragile avec `read_csv_file`

- **Evidence:** `R/annotation.R:59-60` lit `matrice_complexe[p, 3]` et `[p, 2]` par
  position, tandis que `read_csv_file` renvoie les colonnes telles quelles
  (`R/data_read.R:52-53`) et que la vignette dit seulement « au moins 3 colonnes ».
  Si l'ordre des colonnes du CSV change (ex. `F1.ppm` avant `F2.ppm`), l'annotation
  produit des résultats **faux silencieusement**.
- **Impact:** résultats incorrects sans avertissement selon le CSV fourni.
- **Options:** (a) adresser les colonnes par nom et vérifier la présence de
  `F2.ppm`/`F1.ppm`, (b) documenter l'ordre imposé.
- **Status:** fixed

---

### Q15 · Code Quality · Low · Nommage bilingue et indices magiques dans `annotation_graph`

- **Evidence:** mélange dans l'API et les sorties (`Metabolite` major/minuscule,
  `nom_metabolite` français) et `R/annotation_graph.R:46-53` indices de colonne
  magiques (`else 5`, `else 4`) ; `R/annotation_rmn2d_all.R:1` commentaire français
  dans un fichier anglais.
- **Impact:** lisibilité et cohérence du contrat de sortie (colonne 4 ou 5 selon
  le mode `unicite`), risques si l'ordre des colonnes change.
- **Options:** (a) revue de nommage ciblée (sorties), (b) tolérer et documenter.
- **Status:** fixed

---

## Items de la checklist évalués OK / N/A

- Security : aucun secret dans le code ni la configuration (vérifié par recherche) ;
  pas d'injection possible (pas d'I/O shell/SQL) ; pas de service réseau exposé
  (rate limiting / TLS : N/A). La validation d'entrée est le point faible → Q2/Q14.
- Operations & Observability : package R de bureau, pas de service — health/metrics
  N/A. Config : peu de config, mais `R/annotation_rmn2d_all.R:83` viole l'isolation
  → Q1.
- Tests : couverture élevée, déterministe, un seul fichier factice → Q9 ;
  cas limites (bords de tolérance) partiellement couverts.
- Version control : historique bruyant (5 commits « Initial commit »), mais propre
  (`git status` ne montre que `.opencode/` non suivi, cf. Q13).
