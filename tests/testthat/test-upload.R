urls <- function(...) vapply(inrep:::.webdav_targets(...), `[[`, "", "url")

test_that("share links lead to the addresses of the public share", {
  expect_equal(urls("https://cloud.example.org/s/abc123", "a b.csv"), c(
    "https://cloud.example.org/public.php/dav/files/abc123/a%20b.csv",
    "https://cloud.example.org/public.php/dav/files/abc123/a%20b.csv",
    "https://cloud.example.org/public.php/webdav/a%20b.csv"))
  expect_equal(urls("https://cloud.example.org/s/abc123?path=/data", "x.csv")[1],
               "https://cloud.example.org/public.php/dav/files/abc123/data/x.csv")
})

test_that("other WebDAV folders are used as given", {
  expect_equal(urls("https://dav.example.org/folder/", "x.json"), "https://dav.example.org/folder/x.json")
})
