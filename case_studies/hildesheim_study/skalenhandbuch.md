# HilFo-Studie: Skalenhandbuch

**Hildesheimer Forschungsmethoden - Eine Erstsemester Befragung der Universität Hildesheim im Fach Psychologie**

---

## Überblick

Dieses Skalenhandbuch dokumentiert alle verwendeten Instrumente und Skalen der HilFo-Studie. Die Studie erfasst Persönlichkeitsmerkmale (Big Five), wahrgenommenen Stress, Studierfähigkeiten und Statistik-Selbstwirksamkeit von Psychologie-Studierenden der Universität Hildesheim.

---

Das Handbuch beschreibt die Fassung der Befragung, die in diesem Ordner liegt (`HilFo.R`, 29 Items und zwei Schieberegler). Die Kodierung entspricht den Dateien, die `read_hilfo_data.R` erzeugt; dort bekommen die Optionen „Anders“, „Andere“ und „Sonstiges“, die `HilFo.R` als `other` speichert, einen Zahlencode. Andere Fassungen der Befragung und zusammengefasste Seminardatensätze können andere Antwortkategorien und Codes haben.

---

## 1. Soziodemografische Angaben

### 1.1 Alter

**Instruktion:** Wie alt sind Sie?

**Wertelabels:**
- 17 = 17 Jahre
- 18 = 18 Jahre
- 19 = 19 Jahre
- 20 = 20 Jahre
- 21 = 21 Jahre
- 22 = 22 Jahre
- 23 = 23 Jahre
- 24 = 24 Jahre
- 25 = 25 Jahre
- 26 = 26 Jahre
- 27 = 27 Jahre
- 28 = 28 Jahre
- 29 = 29 Jahre
- 30 = 30 Jahre
- 0 = Älter als 30 Jahre

**Skalenniveau:** Verhältnis für 17 bis 30. Der Code 0 fasst alle Älteren zusammen und muss vor einer Berechnung (z. B. Mittelwert) umkodiert oder ausgeschlossen werden.

---

### 1.2 Geschlecht

**Instruktion:** Welches Geschlecht haben Sie?

**Wertelabels:**
- 1 = weiblich
- 2 = männlich
- 3 = divers

**Skalenniveau:** Nominal

---

### 1.3 Wohnstatus

**Instruktion:** Wie wohnen Sie?

**Wertelabels:**
- 1 = Bei meinen Eltern/Elternteil
- 2 = In einer WG/WG in einem Wohnheim
- 3 = Alleine/in abgeschlossener Wohneinheit in einem Wohnheim
- 4 = Mit meinem/r Partner*In (mit oder ohne Kinder)
- 6 = Anders (Freitext in Wohn_Zusatz)

**Skalenniveau:** Nominal

---

### 1.4 Haustier

**Instruktion:** Welches Haustier würden Sie sich wünschen oder haben Sie bereits?

**Wertelabels:**
- 1 = Hund
- 2 = Katze
- 3 = Fisch
- 4 = Vogel
- 5 = Nager
- 6 = Reptil
- 7 = Ich möchte kein Haustier
- 8 = Sonstiges (Freitext in Haustier_Zusatz)

Jede Option hat eine eigene Spalte (`Haustier_Hund`, `Haustier_Katze`, ...) mit 1 = gewählt und 0 = nicht gewählt.

**Skalenniveau:** Nominal (Mehrfachauswahl möglich)

---

### 1.5 Rauchen

**Instruktion:** Rauchen Sie?

**Wertelabels:**
- 1 = Ja
- 2 = Nein

**Skalenniveau:** Nominal (dichotom)

---

### 1.6 Ernährung

**Instruktion:** Wie ernähren Sie sich hauptsächlich?

**Wertelabels:**
- 1 = Vegan
- 2 = Vegetarisch
- 4 = Flexitarisch
- 5 = Omnivor (alles)
- 6 = Andere (Freitext in Ernährung_Zusatz)
- 7 = Pescetarisch

**Skalenniveau:** Nominal

---

## 2. Bildungshintergrund

### 2.1 Schulnoten

**Instruktion:** Welche Note hatten Sie in Englisch bzw. in Mathematik im Abiturzeugnis?

**Wertelabels:**
- 1 = sehr gut (15-13 Punkte)
- 2 = gut (12-10 Punkte)
- 3 = befriedigend (9-7 Punkte)
- 4 = ausreichend (6-4 Punkte)
- 5 = mangelhaft (3-0 Punkte)

**Skalenniveau:** Ordinal

**Anzahl der Items:** 2

| Variablenname | Variablenlabel |
|--------------|----------------|
| Note_Englisch | Schulnote im Fach Englisch |
| Note_Mathe | Schulnote im Fach Mathe |

---

## 3. BFI-2 (Big Five Inventory-2)

**Quelle:**  
Soto, C. J., & John, O. P. (2017). Short and extra-short forms of the Big Five Inventory–2: The BFI-2-S and BFI-2-XS. *Journal of Research in Personality, 68*, 69-81. https://doi.org/10.1016/j.jrp.2017.02.004

**Deutsche Adaptation:**  
Danner, D., Rammstedt, B., Bluemke, M., Lechner, C., Berres, S., Knopf, T., Soto, C. J., & John, O. P. (2019). Das Big Five Inventar 2: Validierung eines Persönlichkeitsinventars zur Erfassung von 5 Persönlichkeitsdomänen und 15 Facetten. *Diagnostica, 65*(3), 121–132. https://doi.org/10.1026/0012-1924/a000218

### Beschreibung

Das BFI-2 ist ein standardisiertes Persönlichkeitsinventar zur Erfassung der Big Five Persönlichkeitsdimensionen. In dieser Studie werden 20 Items (4 pro Dimension) verwendet. Diese Auswahl ist keine der veröffentlichten Kurzformen: BFI-2-S hat 30 Items, BFI-2-XS hat 15. Ihre Kennwerte lassen sich deshalb nicht übertragen.

### Auswertungshinweise

Mit dem BFI-2 können Skalenwerte für die Dimensionen Extraversion, Verträglichkeit, Gewissenhaftigkeit, Negative Emotionalität (früher: Neurotizismus) und Offenheit gebildet werden. Dazu werden die Antwortkategorien von 1 („stimme überhaupt nicht zu") bis 5 („stimme voll und ganz zu") kodiert und anschließend aggregiert. Negativ kodierte Items müssen zuvor rekodiert werden (rekodierter Wert = 6 - Rohwert).

### Instruktion

**Deutsch:** Bitte geben Sie an, inwieweit die folgenden Aussagen auf Sie zutreffen.

### Antwortkategorien

- 1 = stimme überhaupt nicht zu
- 2 = stimme eher nicht zu
- 3 = teils, teils
- 4 = stimme eher zu
- 5 = stimme voll und ganz zu

**Skalenniveau:** Ordinal

**Anzahl der Items:** 20

---

### 3.1 BFI-Extraversion (4 Items)

| Variable | Variablenlabel |
|----------|---|
| BFE_01 | BIG FIVE-Extraversion: Ich gehe aus mir heraus, bin gesellig. |
| BFE_02 | BIG FIVE- Extraversion: Ich bin eher ruhig. |
| BFE_03 | BIG FIVE- Extraversion: Ich bin eher schüchtern. |
| BFE_04 | BIG FIVE- Extraversion: Ich bin gesprächig. |

---

### 3.2 BFI-Verträglichkeit (4 Items)

| Variable | Variablenlabel |
|----------|---|
| BFV_01 | BIG FIVE- Verträglichkeit: Ich bin einfühlsam, warmherzig. |
| BFV_02 | BIG FIVE-Verträglichkeit: Ich habe mit anderen wenig Mitgefühl. |
| BFV_03 | BIG FIVE- Verträglichkeit: Ich bin hilfsbereit und selbstlos. |
| BFV_04 | BIG FIVE-Verträglichkeit: Andere sind mir eher gleichgültig, egal. |

---

### 3.3 BFI-Gewissenhaftigkeit (4 Items)

| Variable | Variablenlabel |
|----------|---|
| BFG_01 | BIG FIVE- Gewissenhaftigkeit: Ich bin eher unordentlich. |
| BFG_02 | BIG FIVE- Gewissenhaftigkeit: Ich bin systematisch, halte meine Sachen in Ordnung. |
| BFG_03 | BIG FIVE- Gewissenhaftigkeit: Ich mag es sauber und aufgeräumt. |
| BFG_04 | BIG FIVE- Gewissenhaftigkeit: Ich bin eher der chaotische Typ, mache selten sauber. |

---

### 3.4 BFI-Neurotizismus (4 Items)

| Variable | Variablenlabel |
|----------|---|
| BFN_01 | BIG FIVE- Neurotizismus: Ich bleibe auch in stressigen Situationen gelassen. |
| BFN_02 | BIG FIVE- Neurotizismus: Ich reagiere leicht angespannt. |
| BFN_03 | BIG FIVE- Neurotizismus: Ich mache mir oft Sorgen. |
| BFN_04 | BIG FIVE- Neurotizismus: Ich werde selten nervös und unsicher. |

---

### 3.5 BFI-Offenheit (4 Items)

| Variable | Variablenlabel |
|----------|---|
| BFO_01 | BIG FIVE- Offenheit: Ich bin vielseitig interessiert. |
| BFO_02 | BIG FIVE- Offenheit: Ich meide philosophische Diskussionen. |
| BFO_03 | BIG FIVE- Offenheit: Es macht mir Spaß gründlich über komplexe Dinge nachzudenken und sie zu verstehen. |
| BFO_04 | BIG FIVE - Offenheit: Mich interessieren abstrakte Überlegungen wenig. |

---

### 3.6 Rekodierung und Skalenbildung

Die folgenden Items müssen rekodiert werden (Formel: 6 - Rohwert):
- BFE_02R (Rekodiert: Ich bin eher ruhig.)
- BFE_03R (Rekodiert: Ich bin eher schüchtern.)
- BFV_02R (Rekodiert: Ich habe mit anderen wenig Mitgefühl)
- BFV_04R (Rekodiert: Andere sind mir eher gleichgültig, egal.)
- BFG_01R (Rekodiert: Ich bin eher unordentlich.)
- BFG_04R (Rekodiert: Ich bin eher der chaotische Typ, mache selten sauber.)
- BFN_01R (Rekodiert: Ich bleibe auch in stressigen Situationen gelassen.)
- BFN_04R (Rekodiert: Ich werde selten nervös und unsicher.)
- BFO_02R (Rekodiert: Ich meide philosophische Diskussionen.)
- BFO_04R (Rekodiert: Mich interessieren abstrakte Überlegungen wenig.)

**Skalenbildung:** Nach der Rekodierung werden die Items pro Dimension gemittelt, um die fünf Dimensionsskalen zu berechnen (BFI_Extraversion, BFI_Vertraeglichkeit, BFI_Gewissenhaftigkeit, BFI_Neurotizismus, BFI_Offenheit).

---

## 4. PSQ (Perceived Stress Questionnaire, Subskala Anforderungen)

**Quelle:**  
Fliege, H., Rose, M., Arck, P., Levenstein, S., & Klapp, B. F. (2001). Validierung des „Perceived Stress Questionnaire“ (PSQ) an einer deutschen Stichprobe. *Diagnostica, 47*(3), 142-152. https://doi.org/10.1026//0012-1924.47.3.142

**Open Test Archive:**  
https://doi.org/10.23668/psycharchives.12937

### Beschreibung

Der PSQ erfasst wahrgenommenen Stress. In dieser Studie wird die Subskala "Anforderungen" mit 5 Items verwendet.

### Instruktion

**Deutsch:** Wie sehr treffen die folgenden Aussagen auf Sie zu?

### Antwortkategorien

- 1 = stimme überhaupt nicht zu
- 2 = stimme eher nicht zu
- 3 = teils, teils
- 4 = stimme eher zu
- 5 = stimme voll und ganz zu

**Skalenniveau:** Ordinal

**Anzahl der Items:** 5

### Items

| Variable | Variablenlabel |
|----------|---|
| PSQ_02 | Ich habe das Gefühl, dass zu viele Forderungen an mich gestellt werden. |
| PSQ_04 | Ich habe zuviel zu tun. |
| PSQ_16 | Ich fühle mich gehetzt. |
| PSQ_29 | Ich habe genug Zeit für mich. R |
| PSQ_30 | Ich fühle mich unter Termindruck. |

### Skalenbildung

**Skalenwert:** PSQ_Stress, Mittelwert der fünf Items von 1 bis 5 (PSQ_29 rekodiert: 6 - Rohwert)

**Hinweis:** Der PSQ hat im Original vier Antwortkategorien (fast nie, manchmal, häufig, meistens) und wird auf 0 bis 100 umgerechnet: ((Mittelwert der Items - 1) / 3) * 100, PSQ_29 dabei als 5 - Rohwert. Diese Formel gilt nicht für die fünf Kategorien dieser Fassung. PSQ_Stress ist deshalb nicht mit veröffentlichten PSQ-Werten vergleichbar.

---

## 5. MWS (Messinstrument für die Wahrnehmung von Studienanforderungen)

**Quelle:**  
Jänsch, V. K., & Bosse, E. (2018). Messinstrument für die Wahrnehmung von Studienanforderungen (MWS). *Zusammenstellung sozialwissenschaftlicher Items und Skalen (ZIS)*. https://doi.org/10.6102/zis263

### Beschreibung

Das MWS erfasst die subjektive Einschätzung der Bewältigung verschiedener Studienanforderungen. In dieser Studie wird die Subskala "Kontakt und Kooperation" (soziale Dimension) mit 4 Items verwendet.

### Auswertungshinweise

Die Items werden pro Subskala zu einem Mittelwert zusammengefasst. Alle Items sind positiv gepolt, wodurch keine Items rekodiert werden müssen.

### Instruktion

**Deutsch:** Wie leicht oder schwer fällt es Ihnen...

### Antwortkategorien

- 1 = sehr schwer
- 2 = eher schwer
- 3 = teils, teils
- 4 = eher leicht
- 5 = sehr leicht

**Skalenniveau:** Ordinal

**Anzahl der Items:** 4

### Items (Subskala Kontakt und Kooperation - soziale Dimension)

| Variable | Variablenlabel |
|----------|---|
| MWS_1_KK | MWS Subskala Kontakt und Kooperation (soziale Dimension): mit dem sozialen Klima im Studiengang zurechtzukommen (z. B. Konkurrenz aushalten) |
| MWS_10_KK | MWS Subskala Kontakt und Kooperation (soziale Dimension): Teamarbeit zu organisieren (z. B. Lerngruppen finden) |
| MWS_17_KK | MWS Subskala Kontakt und Kooperation (soziale Dimension): Kontakte zu Mitstudierenden zu knüpfen (z. B. für Lerngruppen, Freizeit) |
| MWS_21_KK | MWS Subskala Kontakt und Kooperation (soziale Dimension): im Team zusammen zu arbeiten (z. B. gemeinsam Aufgaben bearbeiten, Referate vorbereiten) |

---

## 6. Mitkommen Statistik

### Beschreibung

Zwei Items zur Erfassung der Statistik-Selbstwirksamkeit und des subjektiven Verständnisses der Statistikveranstaltungen.

### Instruktion

**Deutsch:** Geben Sie auf der Linie an, wie sehr Sie zustimmen (0% = stimme gar nicht zu, 100% = stimme voll zu).

### Antwortkategorien

**Erfassungsformat:** Angabe von 0-100 mit Schieberegler. Ein nicht bewegter Schieberegler ist ein fehlender Wert.

**Skalenniveau:** Intervall (kontinuierlich erfasst)

**Anzahl der Items:** 2

### Items

| Variable | Variablenlabel |
|----------|---|
| Statistik_gutfolgen | Bislang konnte ich den Inhalten der Statistikveranstaltungen gut folgen. |
| Statistik_selbstwirksam | Ich bin in der Lage, Statistik zu erlernen. |

**Skalenwert:** Mittelwert beider Items nach Umrechnung auf 1 bis 5: (Wert / 100) * 4 + 1

---

## 7. Stunden pro Woche Vor- und Nachbereitung Statistik

### Instruktion

Wie viele Stunden pro Woche planen Sie für die Vor- und Nachbereitung der Statistikveranstaltungen zu investieren?

### Wertelabels

- 1 = 0 Stunden
- 2 = Maximal 1 Stunde
- 3 = Mehr als 1 aber weniger als 2 Stunden
- 4 = Mehr als 2 aber weniger als 3 Stunden
- 5 = Mehr als 3 aber weniger als 4 Stunden
- 6 = Mehr als 4 Stunden

**Skalenniveau:** Ordinal

---

## 8. Zufriedenheit mit dem Studienort

### Instruktion

Wie zufrieden sind Sie mit Ihrem Studienort Hildesheim?

### Wertelabels

- 1 = gar nicht zufrieden
- 2 = (keine Beschriftung)
- 3 = (keine Beschriftung)
- 4 = (keine Beschriftung)
- 5 = (keine Beschriftung)
- 6 = (keine Beschriftung)
- 7 = sehr zufrieden

**Skalenniveau:** Ordinal

---

## Literaturverzeichnis

Danner, D., Rammstedt, B., Bluemke, M., Lechner, C., Berres, S., Knopf, T., Soto, C. J., & John, O. P. (2019). Das Big Five Inventar 2: Validierung eines Persönlichkeitsinventars zur Erfassung von 5 Persönlichkeitsdomänen und 15 Facetten. *Diagnostica, 65*(3), 121–132. https://doi.org/10.1026/0012-1924/a000218

Fliege, H., Rose, M., Arck, P., Levenstein, S., & Klapp, B. F. (2001). Validierung des „Perceived Stress Questionnaire“ (PSQ) an einer deutschen Stichprobe. *Diagnostica, 47*(3), 142-152. https://doi.org/10.1026//0012-1924.47.3.142

Fliege, H., Rose, M., Arck, P., Levenstein, S., & Klapp, B. F. (2009). PSQ. Perceived Stress Questionnaire. In ZPID (Hrsg.), *Open Test Archive*. Trier: ZPID. https://doi.org/10.23668/psycharchives.12937

Jänsch, V. K., & Bosse, E. (2018). Messinstrument für die Wahrnehmung von Studienanforderungen (MWS). *Zusammenstellung sozialwissenschaftlicher Items und Skalen (ZIS)*. https://doi.org/10.6102/zis263

Soto, C. J., & John, O. P. (2017). Short and extra-short forms of the Big Five Inventory–2: The BFI-2-S and BFI-2-XS. *Journal of Research in Personality, 68*, 69-81. https://doi.org/10.1016/j.jrp.2017.02.004
