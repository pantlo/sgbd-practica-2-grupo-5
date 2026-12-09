\name{diagdual}
\alias{diagdual}
\title{Diagnostic measures from four counts}
\usage{diagdual(vp, fp, fn, vn)}
\arguments{
  \item{vp}{True positives.}
  \item{fp}{False positives.}
  \item{fn}{False negatives.}
  \item{vn}{True negatives.}
}
\description{Computes diagnostic performance from a two-by-two table.}
\details{Counts must be finite nonnegative integers. The total must be between
1 and 2147483647. Proportion intervals use Clopper-Pearson. The diagnostic
odds ratio uses a log-Wald interval if every cell is positive.
Zero denominators produce missing estimates.}
\value{A numeric matrix with one row per indicator and columns for the point
estimate and both 95 percent confidence limits.}
\examples{
diagdual(11, 34, 2, 294)
}

