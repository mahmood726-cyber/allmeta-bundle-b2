# Existing packages only: fail closed on version drift; never install.
print(.libPaths())
wanted <- c(metafor="5.2.1", metadat="1.6.0", clubSandwich="0.7.0", jsonlite="2.0.0")
stopifnot(as.character(getRversion()) == "4.6.0")
for (p in names(wanted)) {
  if (!requireNamespace(p, quietly=TRUE)) stop("Missing package: ", p)
  found <- as.character(packageVersion(p))
  cat(p, found, "\n")
  if (found != wanted[[p]]) stop("Unexpected version: ", p, " ", found)
}
cat("R ENVIRONMENT PASS\n")
