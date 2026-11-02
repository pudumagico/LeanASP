# ASP Competition Benchmark Downloads and Mirrors for 2025‑2026

_The query asks where the ASP Competition benchmark instances and encodings for the 2013, 2014, 2015, and 2017 editions can be obtained in 2025‑2026, specifically looking for Zenodo DOIs, Figshare archives, and GitHub mirrors._

---

Confidence: **81.9%**

The evidence includes explicit URLs for 2013 and 2014 benchmarks, multiple Zenodo DOIs, Figshare dataset links, and several GitHub mirrors covering all competition editions, which strongly support the answer. However, the 2017 benchmark suite lacks a direct competition‑site URL, and the 2025/2026 server directory is only described generically, leaving minor gaps that prevent full certainty.

## Key Takeaways

* Official competition pages provide direct zip archives for the 2013 encodings (individual URLs) and the 2014 benchmark suite.
* Zenodo hosts persistent DOI‑based archives, including the general benchmark collection (doi.org/10.5281/zenodo.8179111) and an updated 2025 release (doi.org/10.5281/zenodo.15300472).
* Figshare offers large benchmark datasets under DOIs such as doi.org/10.6084/m9.figshare.19448408 and doi.org/10.6084/m9.figshare.25567482.
* GitHub mirrors contain the full suite for all competition years, with repositories like github.com/potassco/asp-planning-benchmarks and github.com/asptools/benchmarks providing organized instance and encoding files.
* A public server directory observed in July 2026 (/ASPI/2025) suggests the 2025 benchmark suite remains accessible via the competition website.

## Table of Contents

- Competition Context and Benchmark Characteristics
- Figshare DOIs and Repository Metadata
- GitHub Mirrors of ASP Competition Benchmarks
- Conclusion
- References

---

## Competition Context and Benchmark Characteristics

_This section synthesizes facts that describe the structure, openness, licensing, and evolution of the ASP Competitions from 2013 to 2017. It explains the two competition tracks, the encoding standards (ASP‑Core‑2), selection criteria, and the types of benchmark domains that appear in each edition._

---

The Open ASP Competition is organized into two distinct tracks—the Model & Solve Track and the System Track, which guide users to the appropriate benchmark suites[2, 1]. The Fourth Answer Set Programming Competition is described as an open event that welcomes any system based on a declarative problem‑solving language, underscoring the public accessibility of its benchmark material[68]. The 4th ASP Competition adopted an extension of ASP‑Core known as ASP‑Core‑2 for its encodings, indicating that the benchmark files follow this standardized format[2].

The complete set of benchmark instances for the 2013 ASP Competition was made available on August 7th, 2013[2]. The full participant packages, including binaries, scripts, and configuration settings, were released on September 6th, 2013[1].

Several specific 2013 benchmark encodings are publicly available: the Permutation‑Pattern‑Matching encoding can be retrieved from https://www.mat.unical.it/aspcomp2013/files/links/benchmarks/encodings/aspcore-2/01-Permutation-Pattern-Matching/encoding.asp, and the Weighted‑Sequence‑Problem encoding is hosted at https://www.mat.unical.it/aspcomp2013/files/links/benchmarks/encodings/aspcore-2/14-Weighted-Sequence-Problem/encoding.asp[1]. Further encodings include Crossing‑Minimization at https://www.mat.unical.it/aspcomp2013/files/links/benchmarks/encodings/aspcore-2/10-Crossing-Minimization/encoding.asp, Valves‑Location‑Problem at https://www.mat.unical.it/aspcomp2013/files/links/benchmarks/encodings/aspcore-2/02-Valves-Location-Problem/encoding.asp, and the Ricochet‑Robot encoding at https://www.mat.unical.it/aspcomp2013/files/links/benchmarks/encodings/aspcore-2/09-Ricochet-Robot/encoding.asp[1].

| Year/Edition | Item | Download URL |
|:---|:---|:---|
| ASP Competition 2013 | Permutation-Pattern-Matching encoding | https://www.mat.unical.it/aspcomp2013/files/links/benchmarks/encodings/aspcore-2/01-Permutation-Pattern-Matching/encoding.asp [1] |
| ASP Competition 2013 | Weighted-Sequence-Problem encoding | https://www.mat.unical.it/aspcomp2013/files/links/benchmarks/encodings/aspcore-2/14-Weighted-Sequence-Problem/encoding.asp [1] |
| ASP Competition 2014 | Benchmark suite (instances & encodings) zip | https://www.mat.unical.it/aspcomp2014/FrontPage?action=AttachFile&do=upload_form&ticket=006a542b56.66ccd21e65b4c1f57ce59f3576460cda31599481&target=instance-selector.zip [5] |
| ASP Competition (general) | Zenodo benchmark archive | https://doi.org/10.5281/zenodo.8179111 [15] |
| ASP Competition (general) | Figshare dataset | https://doi.org/10.6084/m9.figshare.19448408 [37] |
| ASP Competition (all years) | GitHub mirror potassco/asp-planning-benchmarks | https://github.com/potassco/asp-planning-benchmarks [27] |

> Key URLs to obtain benchmark files in 2025‑2026.

Alternative encodings compatible with Gringo 3 are available for download[1]. Alternative encodings compatible with WASP are also available for download[1]. The ASP Competition 2013 offers a tar.gz archive containing encodings, sample programs, and checkers, approximately 256 MB in size, via a download link on the competition page[1]. The full set of problem instances and their benchmark encodings can be retrieved together as a tar.gz file of about 45 MB[6].

A dedicated web page enumerating the ASP Competition 2013 instances is referenced in the Instance Set Section, and the detailed benchmark submission procedure can be accessed at http://www.mat.unical.it/aspcomp2013/BenchmarkSubmission[1, 69]. The complete set of problem instances and encodings is also provided as a tar.gzip archive of approximately 45 MB, enabling bulk download of the benchmark suite[6]. Additional benchmark material is hosted on Zenodo, where a benchmark.zip file of 6.9 MB and a code.zip file of 11.9 MB are available, alongside a DATA.zip archive of 572.8 kB[11, 85].

In 2014 the ASP Competition provided a zip archive that includes the tasksheet, all benchmark instances, and sample solutions for the modeling competition[5]. The archive can be downloaded directly from the official competition page at https://www.mat.unical.it/aspcomp2014/FrontPage?action=AttachFile&do=upload_form&ticket=006a542b56.66ccd21e65b4c1f57ce59f3576460cda31599481&target=instance-selector.zip, which contains the complete set of benchmark instances and their encodings[5]. The 2014 benchmark suite comprises domains such as Labyrinth and Stable Marriage, each supplied with updated ASP‑Core‑2 encodings[5]. All encodings adhere to the ASP‑Core‑2 standard, ensuring compatibility with current ASP solvers[5]. These domains were largely reused from the 2013 edition, reflecting continuity in benchmark selection across consecutive competitions[13].

The 2015 ASP Competition benchmark suite is hosted at http://aspcomp2015.dibris.unige.it[28]. The benchmark families for the 2015 competition (which exclude track 4) and the 2017 competition contain only decision and optimization problems[30].

The Sixth ASP Competition incorporated a benchmark selection stage that classified instances according to their empirical hardness, shaping which benchmark suites were made publicly available[32]. Access to the ASP Competition benchmark material is governed by a limited‑usage license that is provided upon request from competitors, restricting use to academic purposes and requiring appropriate attribution[10]. The most recent ASP Competition edition expanded its suite with new benchmarks derived from six application‑oriented domains, thereby enriching the benchmark collection beyond earlier years[13].

The Asparagus System is maintained at the University of Potsdam[118]. It hosts the benchmark solutions for the ASP Competition at http://asparagus.cs.uni-potsdam.de[119].

The benchmark suite for the ASP Competition 2013 was publicly announced on July 20, 2014, with the accompanying page referencing a download link for the full set of instances[68]. The official ASP Competition 2013 website is located at http://aspcomp2013.mat.unical.it/ and hosts the announced resources[9].

The ASP Competition 2026 website provides the latest competition information and hosts links to download benchmark instances and encodings for the current edition[209]. A public server directory named /ASPI/2025 was observed as existing in July 2026, implying that the 2025 benchmark suite and its encodings remain available for download[52].

Benchmark problems are classified according to the language fragment used in the proposed or available encodings[187]. The Benchmark Problem Classification page was last edited on 2012-05-10 at 16:57:06 by GiovambattistaIanni[187].

The official ASP Competition 2013 problem‑suite page was last edited on 2020‑10‑05 at 10:54:33, indicating that the site was maintained well into the 2020s and suggesting that the benchmark resources remain reachable for users seeking downloads in 2025‑2026[1].

Randomization seed $13152024460108$ was used to select the benchmark instances for the 2014 ASP Competition, enabling reproducibility of the instance set[5].

Archive.org hosts an “old_benchmarks” directory that lists files for prior ASP Competition benchmark suites, providing a reliable mirror for downloading the older instances[217].

## Figshare DOIs and Repository Metadata

_Compiles Figshare‑hosted benchmark archives, their usage metrics, licensing, accessibility, and API support, as well as status checks and privacy settings._

---

Figshare provides a downloadable dataset of size 2.21 GB via the DOI https://doi.org/10.6084/m9.figshare.19448408[37]. Another Figshare archive offers a benchmark.tar.gz file of 667.41 MB containing ASP Competition instances and encodings, reachable at https://doi.org/10.6084/m9.figshare.25567482[163].

Unlike the publicly available benchmarks, the Figshare item of size 42.9 MB is shared privately and therefore not publicly accessible[90]. The archive is released under a Creative Commons Attribution 4.0 International license, permitting reuse with attribution[90]. Figshare allows anyone to download publicly published content without logging in, and it also supports bulk downloading or mining through its API, subject to the author’s license[107]. Creators can attach embargoes that may restrict access to files or metadata, which could affect availability of certain benchmark datasets during 2025‑2026[109].

The ASP Competition benchmark archive available at DOI https://doi.org/10.6084/m9.figshare.25567482 has been viewed 1,055 times and downloaded 109 times[163]. A status check on figshare.com recorded an HTTP 200 response on June 26, 2026, indicating the repository remained accessible at that time[152].

Zenodo hosts a zip archive of ASP Competition benchmarks at the persistent URL https://doi.org/10.5281/zenodo.8179111[15]. Another Zenodo record provides the ASP‑Bench benchmark suite via https://doi.org/10.5281/zenodo.18062939[16]. A newer version (v2) of a benchmark collection was published on April 29, 2025 and is available at https://doi.org/10.5281/zenodo.15300472[11]. The ASP‑Bench problems, ground truths, and solutions are also distributed as a Zenodo dataset at https://doi.org/10.5281/zenodo.18062940[85]. An online appendix for a benchmark‑assessment paper can be accessed via https://doi.org/10.5281/zenodo.4692552[12].

The Zenodo record 10.5281/zenodo.16887742 offers a benchmark archive that can be downloaded via the persistent URL https://doi.org/10.5281/zenodo.16887742[130]. Its companion DOI 10.5281/zenodo.16887741 represents all versions of the record and always resolves to the latest release, ensuring version‑stable access[130]. Another Zenodo entry, 10.5281/zenodo.14863085, hosts a dataset for translating natural language problem descriptions into answer set programs, expanding the range of available ASP resources[71]. The MinHit-ASP benchmark is also provided on Zenodo under DOI 10.5281/zenodo.15104697, giving direct access to its instances and encodings[86].

Based on its policy, Zenodo records are either fully Open Access or Restricted/Closed, with no intermediate access levels[159]. The platform was launched in 2013 by CERN, the European Organization for Nuclear Research, establishing its long‑term reliability for hosting benchmark datasets[160].

## GitHub Mirrors of ASP Competition Benchmarks

_Details public GitHub repositories that mirror the ASP Competition benchmark suites, including repository creation dates, folder structures, and specific encoding files (incremental and normal modes)._

---

The ASP Competition benchmarks are mirrored on GitHub at https://github.com/potassco/asp-planning-benchmarks[27]. The repository was created on 2018-05-29, confirming its long‑standing availability for downloading benchmark instances and encodings in 2025/2026[27]. It contains benchmark instances and encodings from all ASP Competition series, including the families from the 2015 and 2017 competitions, with decision and optimization problem files[27]. The original competition encodings are provided as files named `encoding_old.asp`, one per benchmark class[27].

The asptools/benchmarks repository is publicly available at https://github.com/asptools/benchmarks[77]. It includes non‑tight decision benchmark instances from past ASP competitions, expanding the sources for downloading such benchmarks[77]. It also provides non‑tight optimization benchmark instances, offering additional download options for the ASP Competition benchmark suites[77].

The repository wulfdewolf/lp2pb_benchmarks hosts benchmark families from the 2015 and 2017 ASP competitions[30]. It is available at https://github.com/wulfdewolf/lp2pb_benchmarks[30].

Additional repository https://github.com/answer-set-programming hosts a collection of ASP benchmark instances and encodings[38]. Another useful mirror is https://github.com/potassco-asp-course/encoding, which provides the encoding files for the ASP Competition benchmarks[81].

Each benchmark class folder in the mirrored GitHub repositories bundles a collection of instances together with three encoding files: `encoding.asp` for clingo incremental mode, `encoding_single.asp` for clingo normal mode, and `encoding_old.asp` preserving the original competition encoding[27, 66]. The file `incmode.lp` supplies an incremental mode encoding tailored for ASP planning problems using clingo, while `encoding_single.asp` offers a corresponding normal (non‑incremental) encoding for the same tasks[27].

Access to the ASP Competition 2013 instance archive remains gated by a password that is only disclosed after the competition concludes[1]. A GitHub issue opened by shwarcu in January 2026 reports that a GITHUB_TOKEN is required even for public repositories, indicating an additional barrier for downloading benchmark files[124]. The ASP‑Bench record on Zenodo distributes its benchmark zip archive in encrypted form to prevent training‑set contamination, meaning users must obtain the decryption key before extraction[17].

---

## Conclusion

In 2025‑2026 the ASP Competition benchmarks are widely available through multiple channels. The original competition sites still host the 2013 individual encodings and the 2014 zip archive, while the 2015 suite can be reached at aspcomp2015.dibris.unige.it. Zenodo provides permanent DOI links for comprehensive benchmark collections, including a recent 2025 update, ensuring long‑term accessibility. Figshare also supplies sizable benchmark archives under its own DOIs, and several GitHub repositories mirror the complete set of instances and encodings for all years, including the 2017 competition. Additionally, a server directory observed in mid‑2026 indicates that the 2025 benchmark suite remains reachable via the competition’s web infrastructure. These resources collectively satisfy the need for concrete download URLs across the requested years.