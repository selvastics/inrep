# inrep 0.3.5

## Saved data

* The JSON file of a participant contains the participant id and the item ids, and its name ends with part of the participant id.
* `session_save = TRUE`, set in `create_study_config()` or `launch_study()`, keeps one backup file per participant in `study_data/<study key>/sessions/`.
* `log_data = TRUE` writes page times, inputs and clicks of each participant to `study_data/<study key>/log/`.
* `launch_study(save_data = TRUE)` writes one CSV file per participant; `read_study_data()` reads them into one data frame.
* Page-flow studies upload one JSON file per participant if `webdav_url` is set, unless the study reports an upload of its own.

## Adaptive testing

* `fast_item_selection` is `FALSE` and `adaptive_start` is 1 by default, so that items are selected by information from the first item on. For the earlier behaviour set `fast_item_selection = TRUE` and `adaptive_start` to `min_items`.
* GRM responses coded from 0 are scored correctly.
* The 1PL model keeps the common slope of the item bank.
* `fixed_items` no longer lowers `min_items`.
* `max_session_duration` is `NULL` by default (no limit).

## Study pages

* The limits of number fields (`min`, `max`) are checked when a page is left.
* The default background questions, the results page and the item table follow the study language, also after a language switch.
* A restart clears the answers to the background questions.
* If an answer is missing, the page stays at the message.
* The fonts Inter and Lora are part of the package. No page requests them from a font server.

## Deprecated

* Functions that duplicated another way of doing the same job are deprecated and listed with their replacements in `?"inrep-deprecated"`.
* `generate_llm_prompt()`, `enable_llm_assistance()` and `get_llm_assistance_settings()` are deprecated. An AI assistant works better with the package repository itself, see the README.
