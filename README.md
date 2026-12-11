# nf-variant-calling

A small Nextflow pipeline I am building in stages to learn Nextflow and clinical-genomics workflows.

**All five roadmap stages are done.** FASTQC (raw reads) + FASTP (trimming) -> BWA-MEM + samtools (sorted, indexed BAM) -> bcftools (VCF) -> SnpEff -> MULTIQC (one report).

```
samplesheet.csv --> FASTQC ----------\
               \--> FASTP --(json)----+--> MULTIQC --> multiqc_report.html
                       \--> *.trim.fastq.gz --> BWA_MEM --> SAMTOOLS_INDEX --(flagstat)--> MultiQC
                                          ^                 \--> BCFTOOLS_CALL --(stats)--> MultiQC
                    genome.fasta --> BWA_INDEX

BCFTOOLS_CALL --(VCF)--> SNPEFF_ANN --(stats)--> MultiQC     (only with --gtf)
                             ^
      genome.fasta + genes.gtf --> SNPEFF_BUILD
```

## Run it

Requirements: Java 17+, [Nextflow](https://www.nextflow.io/), Docker (or Singularity/Apptainer).

```bash
# tiny public test data, about a minute
nextflow run . -profile test,docker

# your own data
nextflow run . -profile docker --input samplesheet.csv --fasta genome.fasta --gtf genes.gtf --outdir results
```

For amplicon (PCR) data, add `--primer_bed primers.bed` to trim primers with iVar. The BED file must match the
primer kit and use the same reference as `--fasta`.

Samplesheet (leave `fastq_2` empty for single-end reads):

```csv
sample,fastq_1,fastq_2
S1,/path/S1_R1.fastq.gz,/path/S1_R2.fastq.gz
```

Results appear in `results/`: `fastqc/`, `fastp/`, `alignment/` (BAM, BAI, flagstat), `primer_trim/` (iVar log, with `--primer_bed`), `variants/` (VCF, index, stats; set `--ploidy`, default 2; up to `--max_depth` 10000 reads per position; calls under `--min_qual` 20 or `--min_depth` 10 are marked `LowQual`, and MultiQC counts only `PASS`), `annotation/` (with `--gtf`: annotated VCF and SnpEff stats, covering all calls including `LowQual`), `multiqc/multiqc_report.html`, and
`pipeline_info/` (timeline, resource report, trace).

## Quick wiring check without any tools installed

```bash
nextflow run . -profile test -stub-run
```

Every process has a `stub:` block, so this runs the whole workflow with fake outputs in seconds.

## Tests

Install [nf-test](https://www.nf-test.com/installation/), then run `nf-test test` (needs Docker and network
access). The tests are in `tests/`: the whole pipeline, FASTP with single-end reads, and the variant filter.

## Roadmap

- [x] Stage 1: QC and trimming
- [x] Stage 2: alignment (BWA-MEM) + samtools sort/index
- [x] Stage 3: variant calling (bcftools mpileup/call)
- [x] Stage 4: annotation (SnpEff)
- [x] Stage 5: nf-test tests (whole pipeline, FASTP, BCFTOOLS_CALL)

`assets/sarscov2_test.gtf` is the nf-core test GTF with two changes: each gene has its own `transcript_id`
(the original gives every gene the same one), and `orf1ab` is split into `orf1a` and `orf1b`, because SnpEff
loses the reading frame at the ribosomal frameshift. Add 4401 to an `orf1b` protein position to get the
`pp1ab` position.

## Learning notes - what each file teaches

| File | Concept |
|---|---|
| `main.nf` | channels, `splitCsv`, `map`, `mix`, `collect`, the `meta` map |
| `modules/local/*.nf` | processes: input/output, `script:`, `stub:`, `publishDir`, `tag`, `label` |
| `nextflow.config` | params, resource labels, retry strategy, profiles, run reports |
| `conf/test.config` | test profile with remote data |
| `.github/workflows/ci.yml` | continuous integration |

Things to try:

1. Run twice and watch `-resume` skip finished tasks: `nextflow run . -profile test,docker -resume`.
2. Change `fastp_args` (e.g. `--fastp_args "--cut_tail"`) and see only FASTP and MULTIQC re-run.
3. Open `results_test/pipeline_info/timeline.html` and find the slowest step.
4. Look inside a `work/xx/yyyy/` folder: `.command.sh` is the exact command that ran.
