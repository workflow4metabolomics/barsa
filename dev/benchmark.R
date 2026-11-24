# Benchmark annotation() — after rbind refactor
# Runs against the current source via load_all() so the benchmark exercises the
# new code (the installed library build may predate this change).
devtools::load_all(".")
set.seed(1)
m <- data.frame(id = 1:2000,
                F2.ppm = round(runif(2000, 0, 9), 3),
                F1.ppm = round(runif(2000, 0, 9), 3))
bdd <- get_reference_database("cosy")
print(system.time(annotation(m, bdd, "COSY", 0.01, 0.01)))
