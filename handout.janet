# Handout PDF of the report or of the slides.
#
#   janet handout.janet report|slides [--ref <tag>] [--keep]
#
# report: paper.md as an A4 handout. slides: slides.md, a Present Star deck,
# as one 16:9 page per slide. Runs pandoc to produce HTML with embedded CSS,
# then a headless Chromium-based browser (Edge or Chrome, or the one named
# by $BROWSER) with --print-to-pdf, as reading-edition.janet does.
#
# --ref builds from a tag (or any commit) instead of the working tree: the
# source, its bibliography and paper.jdn are taken from it with git show,
# and the tag name appears in the header or footer. --keep copies the PDF
# to readings/, refusing to overwrite a handout already kept there.
#
# The PDF goes to build/handout/<slug>_v<draft>_handout.pdf for the report
# and build/handout/<slug>_slides_v<version>_handout.pdf for the slides. The
# slug comes from paper.jdn, the version from the front matter: draft: in
# paper.md, version: in slides.md.
#
# A deck has a front matter (`key: value` lines closed by ---, optionally
# opened by --- too), slides parted by --- lines (not inside code fences),
# and optionally further sections, each opened by a === line and a front
# matter of its own. Each slide's footer shows its section's title.

(def usage "usage: janet handout.janet report|slides [--ref <tag>] [--keep]")

(def work-dir "build/handout")

(def browsers
  ["C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
   "C:/Program Files/Microsoft/Edge/Application/msedge.exe"
   "C:/Program Files/Google/Chrome/Application/chrome.exe"
   "/usr/bin/microsoft-edge"
   "/usr/bin/google-chrome"
   "/usr/bin/chromium"
   "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"])

(defn fail [code & msg]
  (eprint ;msg)
  (os/exit code))

(defn front-matter
  "The YAML front matter of text, or an empty string."
  [text]
  (if-let [m (peg/match ~(* "---\n" (<- (to (* "\n" (+ "---" "...") (+ "\n" -1)))))
                        text)]
    (first m)
    ""))

(defn deck-front-matter
  "The front matter a Present Star deck opens with, with or without its
  opening ---."
  [text]
  (def body (string/triml (if (string/has-prefix? "---\n" text) (string/slice text 4) text)))
  (string/join (take-until |(= "---" (string/trimr $)) (string/split "\n" body)) "\n"))

(defn yaml-value
  "Value of a top-level `key: value` line in front matter, unquoted."
  [fm key]
  (if-let [m (peg/match ~(any (+ (* "\n" ,key ":" (any " ")
                                    (<- (some (if-not "\n" 1))))
                                 1))
                        (string "\n" fm))]
    (if-let [v (first m)]
      (let [v (string/trim v)]
        (if (and (> (length v) 1) (string/has-prefix? "\"" v) (string/has-suffix? "\"" v))
          # double-quoted, as init.janet writes it: undo \" and \\
          (first (peg/match ~(% (any (+ (* "\\" (<- 1)) (<- 1)))) (string/slice v 1 -2)))
          (string/trim v "\"'"))))))

(defn mkdirs [path]
  (var acc (if (string/has-prefix? "/" path) "/" ""))
  (each part (string/split "/" (string/replace-all "\\" "/" path))
    (unless (empty? part)
      (set acc (if (or (empty? acc) (= acc "/")) (string acc part) (string acc "/" part)))
      (unless (os/stat acc) (os/mkdir acc)))))

(defn file-uri [path]
  (def p (string/replace-all "\\" "/" path))
  (string "file://" (if (string/has-prefix? "/" p) "" "/") (string/replace-all " " "%20" p)))

(defn find-browser []
  (or (os/getenv "BROWSER")
      (find os/stat browsers)
      (error "no Edge or Chrome found; set BROWSER to a Chromium-based browser")))

(defn run [& args]
  (def code (os/execute args :p))
  (unless (zero? code)
    (error (string/format "%s exited with %d" (first args) code))))

(defn git-show
  "Contents of path at ref."
  [ref path]
  (def proc (os/spawn ["git" "show" (string ref ":" path)] :p {:out :pipe}))
  (def out (:read (proc :out) :all))
  (unless (zero? (os/proc-wait proc)) (fail 1 "git show " ref ":" path " failed"))
  (string out))

(defn html-escape [s]
  (->> s
       (string/replace-all "&" "&amp;")
       (string/replace-all "<" "&lt;")
       (string/replace-all ">" "&gt;")))

(defn css-string [s]
  (string "\"" (->> s (string/replace-all "\\" "\\\\") (string/replace-all "\"" "\\\"")) "\""))

(defn report-css [title right]
  (string
    ```
@page {
  size: A4; margin: 18mm 20mm 18mm 20mm;
  @top-left { content: ``` (css-string title) ```; font-family: 'DejaVu Sans', Verdana, sans-serif; font-size: 7pt; color: #555; text-transform: uppercase; }
  @top-right { content: ``` (css-string right) ```; font-family: 'DejaVu Sans', Verdana, sans-serif; font-size: 7pt; color: #555; text-transform: uppercase; }
  @bottom-center { content: counter(page) " / " counter(pages); font-family: 'DejaVu Sans', Verdana, sans-serif; font-size: 7pt; color: #555; }
}
html { font-family: 'Liberation Serif', 'Times New Roman', 'DejaVu Serif', serif; font-size: 11pt; line-height: 1.4; color: #111; }
body { margin: 0; padding: 0; max-width: none; text-align: left; hyphens: none; }
header#title-block-header { margin: 0 0 1.4em; padding-bottom: 0.6em; border-bottom: 1px solid #999; }
h1, h2, h3 { font-family: 'DejaVu Sans', Verdana, sans-serif; color: #111; break-after: avoid; }
h1.title { font-size: 20pt; line-height: 1.15; margin: 0 0 0.2em; }
p.subtitle { font-size: 13pt; font-style: italic; margin: 0 0 0.6em; }
p.author, p.date { margin: 0 0 0.15em; font-size: 10pt; }
h1 { font-size: 15pt; } h2 { font-size: 13pt; margin: 1.2em 0 0.5em; } h3 { font-size: 11pt; }
p { margin: 0 0 0.6em; orphans: 3; widows: 3; }
ul, ol { margin: 0.2em 0 0.7em; padding-left: 1.3em; }
blockquote { margin: 0.4em 0 0.8em; padding-left: 0.8em; border-left: 2px solid #bbb; color: #333; }
table { border-collapse: collapse; margin: 0.4em 0 0.9em; font-size: 9.5pt; }
th, td { border-bottom: 0.5px solid #aaa; padding: 0.25em 0.6em 0.25em 0; text-align: left; vertical-align: top; }
code { font-family: 'DejaVu Sans Mono', monospace; font-size: 8.5pt; }
pre { white-space: pre-wrap; background: #f4f4f4; padding: 0.5em 0.7em; font-size: 8.5pt; }
div#refs { font-size: 9.5pt; }
a { color: inherit; text-decoration: none; }
```))

# A simpler take on Present Star's slides.css: a projector's proportions,
# everything sized by the slide's width, and Nord's light colours.
(def slides-css
  ```
@page { size: 254mm 142.875mm; margin: 0; }
html, body { margin: 0; padding: 0; max-width: none; background: #eceff4; }
body { font-family: 'DejaVu Sans', 'Segoe UI', Verdana, sans-serif; color: #2e3440; }
.slide { container-type: inline-size; width: 254mm; height: 142.875mm; overflow: hidden; display: flex; flex-direction: column; background: #eceff4; break-after: page; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
.slide:last-child { break-after: auto; }
.slide .body { flex: 1; display: flex; flex-direction: column; justify-content: center; gap: 2cqw; padding: 4.5cqw 6cqw 0; font-size: 2.1cqw; line-height: 1.35; }
.slide .body > * { margin: 0; }
.slide h1, .slide h2, .slide h3 { font-weight: 700; margin: 0; }
.slide h1 { font-size: 5.2cqw; line-height: 1.1; padding-bottom: 1cqw; border-bottom: 0.5cqw solid #5e81ac; }
.slide h2 { font-size: 3.4cqw; line-height: 1.15; color: #5e81ac; }
.slide h3 { font-size: 2.4cqw; }
.slide ul, .slide ol { padding-left: 1.2em; }
.slide li + li { margin-top: 0.35em; }
.slide a { color: #5e81ac; }
.slide img { max-width: 100%; max-height: 40cqw; object-fit: contain; align-self: center; }
.slide table { align-self: flex-start; border-collapse: collapse; }
.slide th, .slide td { padding: 0.6cqw 1.6cqw 0.6cqw 0; border-bottom: 0.15cqw solid #d8dee9; text-align: left; vertical-align: top; }
.slide th { border-bottom: 0.3cqw solid #5e81ac; }
.slide blockquote { padding-left: 2cqw; border-left: 0.6cqw solid #5e81ac; font-style: italic; }
.slide code { font-family: 'DejaVu Sans Mono', Consolas, monospace; }
.slide :not(pre) > code { padding: 0 0.25em; border-radius: 0.2em; background: #d8dee9; }
.slide pre { padding: 1cqw 2cqw; border-radius: 0.8cqw; background: #1f2024; color: #f1f0ea; font-size: 1.8cqw; white-space: pre-wrap; }
.slide .foot { display: flex; justify-content: space-between; gap: 2cqw; padding: 0 6cqw 2.5cqw; font-size: 1.1cqw; color: #4c566a; }
```)

(defn split-deck
  "Slides of a Present Star deck, each as [section-title markdown]."
  [text]
  (def lines (string/split "\n" text))
  (def slides @[])
  (var title nil)
  (var i 0)
  # The front matter may be opened by a --- of its own; either way it is
  # `key: value` lines closed by ---.
  (defn read-front-matter []
    (while (and (< i (length lines)) (empty? (string/trim (lines i)))) (++ i))
    (when (and (< i (length lines)) (= "---" (string/trimr (lines i)))) (++ i))
    (when (and (< i (length lines)) (peg/match '(* (some (range "az" "AZ" "09" "__" "--")) ":") (lines i)))
      (def start i)
      (while (and (< i (length lines)) (not= "---" (string/trimr (lines i)))) (++ i))
      (def fm (string/join (array/slice lines start i) "\n"))
      (++ i)
      (set title (or (yaml-value fm "title") title))))
  (var current @[])
  (defn flush []
    (def md (string/trim (string/join current "\n")))
    (unless (empty? md) (array/push slides [title md]))
    (set current @[]))
  (read-front-matter)
  (var fenced false)
  (while (< i (length lines))
    (def line (lines i))
    (def bare (string/trimr line))
    (cond
      (string/has-prefix? "```" (string/triml line))
      (do (set fenced (not fenced)) (array/push current line) (++ i))

      (and (not fenced) (= bare "---"))
      (do (flush) (++ i))

      (and (not fenced) (= bare "==="))
      (do (flush) (++ i) (read-front-matter))

      (do (array/push current line) (++ i))))
  (flush)
  slides)

(defn deck-markdown [slides footer]
  (def total (length slides))
  (string/join
    (seq [[n [title md]] :pairs slides]
      (string "::: slide\n::: body\n" md "\n:::\n\n"
              "<div class=\"foot\"><span>" (html-escape (or title "")) "</span>"
              "<span>" (html-escape footer) "</span>"
              "<span>" (+ n 1) " / " total "</span></div>\n:::\n"))
    "\n"))

(defn parse-args [args]
  (def opts @{})
  (var i 0)
  (while (< i (length args))
    (def a (args i))
    (cond
      (index-of a ["report" "slides"]) (do (when (opts :what) (fail 2 usage)) (put opts :what a))
      (= a "--keep") (put opts :keep true)
      (= a "--ref") (do (unless (< (+ i 1) (length args)) (fail 2 usage))
                        (put opts :ref (args (++ i))))
      (fail 2 "unknown argument: " a "\n" usage))
    (++ i))
  (unless (opts :what) (fail 2 usage))
  opts)

(defn main [_ & args]
  (def opts (parse-args args))
  (def ref (opts :ref))
  (def slides? (= "slides" (opts :what)))
  (def src-name (if slides? "slides.md" "paper.md"))
  (defn source [path]
    (if ref (git-show ref path)
      (do (unless (os/stat path) (fail 1 "no " path " here; run handout.janet in the root of a paper"))
        (slurp path))))

  (def text (string/replace-all "\r\n" "\n" (source src-name)))
  (def fm (if slides? (deck-front-matter text) (front-matter text)))
  (def slug (get (parse (source "paper.jdn")) :slug))
  (unless slug (fail 1 "no :slug in paper.jdn"))
  (def version (yaml-value fm (if slides? "version" "draft")))
  (unless version (fail 1 src-name " has no " (if slides? "version:" "draft:") " in its front matter"))
  (def name (string slug (if slides? "_slides" "") "_v" version "_handout.pdf"))
  (def kept (string "readings/" name))
  (when (and (opts :keep) (os/stat kept)) (fail 1 "refusing to overwrite " kept))

  (mkdirs work-dir)
  (def work (os/realpath work-dir))
  (def root (os/cwd))
  (def html (string work "/" (if slides? "slides" "report") ".html"))
  (def css-path (string work "/" (if slides? "slides" "report") ".css"))
  (def title (or (yaml-value fm "title") ""))

  # The report is converted where its bibliography lies: in the paper's
  # root, or in build/handout/ with the files exported from the ref.
  (def [md-path pandoc-dir]
    (if slides?
      (let [p (string work "/slides-deck.md")]
        (spit p (deck-markdown (split-deck text)
                               (string (if ref (string ref " · ") "") "slides v" version)))
        [p work])
      (if ref
        (do (spit (string work "/paper.md") text)
            (when-let [bib (yaml-value fm "bibliography")]
              (spit (string work "/" bib) (git-show ref bib)))
            [(string work "/paper.md") work])
        [(string root "/paper.md") root])))
  (spit css-path (if slides? slides-css
                   (report-css title (string "Draft " version (if ref (string " · " ref) "")))))

  (def resource-path (string/join ["." root] (if (= :windows (os/which)) ";" ":")))
  (os/cd pandoc-dir)
  (defer (os/cd root)
    (run "pandoc" md-path "-f" "markdown+pipe_tables+fenced_divs+footnotes"
         "-t" "html5" "-s" "--embed-resources" (string "--resource-path=" resource-path)
         "--metadata" (string "pagetitle=" (if (empty? title) "Handout" title))
         ;(if (yaml-value fm "lang") [] ["--metadata" "lang=en"])
         ;(if (and (not slides?) (yaml-value fm "bibliography")) ["--citeproc"] [])
         "--css" css-path "-o" html))

  (def pdf (string work "/" name))
  (when (os/stat pdf) (os/rm pdf))
  (run (find-browser) "--headless" "--disable-gpu" "--no-first-run"
       "--no-default-browser-check" "--no-pdf-header-footer"
       "--run-all-compositor-stages-before-draw" "--virtual-time-budget=10000"
       (string "--user-data-dir=" work "/profile")
       (string "--print-to-pdf=" pdf) (file-uri html))
  (unless (os/stat pdf) (error (string "no PDF written to " pdf)))
  (print "ok " work-dir "/" name)

  (when (opts :keep)
    (mkdirs "readings")
    (spit kept (slurp pdf))
    (print "kept " kept)))
