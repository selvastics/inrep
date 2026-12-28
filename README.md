

<table width="100%"><tr>
<td><h1>inrep: Instant Reports for Adaptive Assessments</h1></td>

<td align="right" width="160">
  <a href="https://github.com/selvastics/inrep">
    <img src="man/figures/inrep_logo.png" alt="inrep hex logo" height="130"/>
  </a>
</td>
</tr></table>

## Overview

**inrep** (instant reports) runs questionnaires and tests as Shiny apps in R and gives each participant a report at the end of the session. Because the study runs in R, the report can use the same scoring as the later analysis, for example a person estimate from a calibrated IRT model.

inrep does not calibrate items. Researchers calibrate with the software they prefer, for example TAM or mirt; the vignettes show it with TAM (Robitzsch, Kiefer & Wu). With a calibration, a study can give each participant only part of the items, in booklets or adaptively, and still report everyone on the same scale.

![A short study in inrep](man/figures/inrep_previewer.gif)

### Key features

- Fixed, booklet and adaptive designs. In adaptive mode inrep selects items by Fisher information and estimates ability by EAP, with the item parameters (1PL, 2PL, 3PL or GRM) held fixed.
- Page flows (`custom_page_flow`) with custom HTML pages, demographics, item pages and results pages; `item_indices` can be a function, for example to draw a booklet per participant.
- Interface labels in English, German, Spanish and French; item and page text can be given in a second language with `_en` fields.
- Themes, including high-contrast, large-text and dyslexia-friendly variants. These are style sheets, not a tested accessibility standard.
- Results pages filled by your own `results_processor` function; export as RDS, CSV or JSON, a PDF report, and optional upload to a WebDAV server.

## Installation

inrep is installed from GitHub:

```r
install.packages("remotes")
remotes::install_github("selvastics/inrep")
```

R is available from [CRAN](https://cran.r-project.org) and RStudio from [Posit](https://posit.co/download/rstudio-desktop/). If the installation asks for build tools, install [Rtools](https://cran.r-project.org/bin/windows/Rtools/) on Windows, or run `xcode-select --install` in the Terminal on macOS.

### Dependencies

The package requires R >= 4.1.0 and imports **shiny**, **later** and **jsonlite**. Packages such as **ggplot2** (plots in reports), **TAM** or **mirt** (calibration, done outside inrep) and **rmarkdown** with **tinytex** (PDF reports) are suggested and only needed for the corresponding features.

## Quick Start

### Non-Adaptive Testing (Fixed questionnaire)

```r
library(inrep)
data(bfi_items)

# Traditional questionnaire with fixed item order
config_fixed <- create_study_config(
  name = "Personality Questionnaire",
  adaptive = FALSE,        # Disable adaptive testing
  max_items = 5,          # Show the first 5 items in order
  theme = "hildesheim"
)

# Launch the study
launch_study(config_fixed, bfi_items)
```

### Adaptive Testing (IRT-based)

The parameters in `bfi_items` are simulated and all 30 items are treated as one dimension, so this example only shows the mechanics. A real adaptive test needs a calibrated, unidimensional item bank.

```r
library(inrep)
data(bfi_items)

# Adaptive administration with simulated GRM parameters
config <- create_study_config(
  name = "Adaptive Personality Assessment",
  model = "GRM",           # Graded Response Model
  adaptive = TRUE,         # Enable adaptive testing (default)
  max_items = 15,
  min_items = 5,
  min_SEM = 0.3,          # Stop when precision reached
  demographics = c("Age", "Gender"),
  theme = "Professional"
)

# Launch the study
launch_study(config, bfi_items)
```

The vignettes go through a complete study: `browseVignettes("inrep")` after an installation with `build_vignettes = TRUE`, or the files in [vignettes](vignettes).

## Main Functions

* **Study management:** `launch_study()`, `create_study_config()`
* **Data:** `launch_study(save_data = TRUE)` writes one CSV file per participant; `read_study_data()` reads them into one data frame
* **Scoring and item selection (fixed item parameters):** `estimate_ability()`, `select_next_item()`, `validate_item_bank()`

## Example Datasets

* `bfi_items`: 30 Big Five items with wording based on the BFI and BFI-2 (source and terms in `?bfi_items`) and invented GRM parameters
* `math_items`: 40 placeholder items (no real item text) with simulated GRM parameters
* `cognitive_items`: 50 informal items with simulated 2PL values, without answer options or a key; meant for trying out `run_simulation()`

## Configuration

* Themes (case-insensitive): `Light`, `Professional`, `Midnight`, `Ocean`, `Forest`, `Berry`, `Sunset`, `Sepia`, `Paper`, `Monochrome`, `Vibrant`, `Darkblue`, `Dark-Mode`, `hildesheim`, `inrep`, and the variants `High-Contrast`, `Large-Text`, `Dyslexia-Friendly`, `Colorblind-Safe`, `Accessible-Blue`. `get_available_themes()` lists all theme files.
* Interface languages (`language` in `create_study_config()`): `en`, `de`, `es`, `fr`

## Building a study without writing all the code

[inrep Studio](https://selvastics.shinyapps.io/inrep-studio/) is a separate Shiny app in which a study is put together on screen. It writes the R code for the study.

![inrep Studio](man/figures/prev2025-12-06_181825.png)

For anything beyond that, we suggest working with an AI assistant that has the whole package repository at hand. We use Claude Code: clone this repository, open it there and describe the study. The assistant then reads the functions, vignettes and case studies instead of guessing their arguments. Test the study before collecting data, as with any other script.

## Maintenance

inrep is written and maintained by Clievins Selva. Since 2025, maintenance is done with the help of Claude (Anthropic). All changes are supervised by the author, who is responsible for the package.

Changes are listed in [NEWS.md](NEWS.md). Please report problems in the [issue tracker](https://github.com/selvastics/inrep/issues). `citation("inrep")` shows how to cite the package.

## License

inrep is free to use, modify and share for research, teaching and other non-commercial purposes, with credit to the project and its author. Commercial use needs written permission. See [LICENSE](LICENSE).

## Support

**Author:** Clievins Selva  
**Affiliation:** University of Hildesheim  
**Contact:** [selva@uni-hildesheim.de](mailto:selva@uni-hildesheim.de)
