# Actions agreed — barsa quality audit

Statut : `agreed` = décidé avec l'utilisateur ; `done` = implémenté et vérifié.
Mise à jour : 2026-11-24.

| Finding ID | Action | Plan (writing-plans?) | Approved by user (yes/no) | Status |
|------------|--------|----------------------|---------------------------|--------|
| Q1 | Fix — supprimer `options(max.print = ...)` de `annotation_rmn2d_all()` ; petit test de non-effet de bord | Vous | yes | done |
| Q2 | Fix — valider les entrées avec `stop()` clairs (types list/data.frame, flags 0/1, matrice non-NULL si flag actif, ≥1 séquence demandée) | Vous | yes | done |
| Q3 | Fix — refactor sans `rbind` dans les boucles (annotations, duplicates, unicity) + benchmark/test de perf | Vous | yes | done |
| Q4 | Fix — unifier le filtrage du seuil sur `>=` entre `annotation_rmn2d_one` et `annotation_rmn2d_all` (adapté le test existant) | Vous | yes | done |
| Q5 | Fix — renommer les paramètres de `annotation_rmn2d_all` : `tol_ppm1`→`ppm1_tol`, `tol_ppm2_jres`→`ppm2_tol_jres`, `tol_ppm2_c`→`ppm2_tol_c` ; breaking change dans NEWS | Vous | yes | done |
| Q6 | Fix — câbler la base utilisateur dans `annotation_rmn2d_all` (paramètres `bdd_<seq>`) ; clarifier export/`@keywords internal` de `get_reference_database` | Vous | yes | done |
| Q7 | Fix — supprimer le code mort dans `annotation()` (`annotations`, `e <- simpleMessage`, `tryCatch` vide) | Vous | yes | done |
| Q8 | Fix — créer un README + corriger les passages inachevés/fautes des vignettes (« Figure x », phrases coupées, typos) | Vous | yes | done |
| Q9 | Fix — supprimer `test-fonction_name.R` factice, le remplacer si pertinent | Vous | yes | done |
| Q10 | Fix — utiliser `viridisLite::viridis()` directement, supprimer `R/viridis.R` et sa doc | Vous | yes | done |
| Q11 | Fix — nettoyer `inst/extdata` : supprimer les `.RData` dupliqués et les `matrice_*.rda` non référencés (après vérification) | Vous | yes | done |
| Q12 | Fix — ajouter GitHub Actions (R-CMD-check multi-OS + upload couverture covr) | Vous | yes | done |
| Q13 | Fix — compléter `.Rbuildignore` (.opencode, .superpowers, docs, review, quality-audit) et `.gitignore` (*.Rcheck) | Vous | yes | done |
| Q14 | Fix — adresser les colonnes par nom (F2.ppm/F1.ppm) dans `annotation()` avec erreur claire si absentes ; adapter `read_csv_file`/doc | Vous | yes | done |
| Q15 | Fix — cohérence ciblée du nommage des sorties/erreurs visibles + noms de colonnes magiques dans `annotation_graph` | Vous | yes | done |
