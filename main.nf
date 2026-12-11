#!/usr/bin/env nextflow

include { FASTQC  } from './modules/local/fastqc'
include { FASTP   } from './modules/local/fastp'
include { MULTIQC } from './modules/local/multiqc'
include { BWA_INDEX      } from './modules/local/bwa_index'
include { BWA_MEM        } from './modules/local/bwa_mem'
include { SAMTOOLS_INDEX } from './modules/local/samtools_index'
include { BCFTOOLS_CALL  } from './modules/local/bcftools_call'
include { SNPEFF_BUILD   } from './modules/local/snpeff_build'
include { SNPEFF_ANN     } from './modules/local/snpeff_ann'

workflow {
    if (!params.input) {
        error "Please provide a samplesheet: --input samplesheet.csv"
    }
    if (!params.fasta) {
        error "Please provide a reference genome: --fasta genome.fasta"
    }

    ch_reads = channel
        .fromPath(params.input, checkIfExists: true)
        .splitCsv(header: true)
        .map { row ->
            def single_end = !row.fastq_2
            def meta  = [ id: row.sample, single_end: single_end ]
            def reads = single_end ? [ file(row.fastq_1, checkIfExists: true) ]
                                   : [ file(row.fastq_1, checkIfExists: true),
                                       file(row.fastq_2, checkIfExists: true) ]
            [ meta, reads ]
        }

    FASTQC(ch_reads)
    FASTP(ch_reads)

    BWA_INDEX(file(params.fasta, checkIfExists: true))
    BWA_MEM(FASTP.out.reads, BWA_INDEX.out.index)
    SAMTOOLS_INDEX(BWA_MEM.out.bam)

    BCFTOOLS_CALL(SAMTOOLS_INDEX.out.bam_bai, file(params.fasta, checkIfExists: true))

    ch_snpeff_stats = channel.empty()
    if (params.gtf) {
        SNPEFF_BUILD(file(params.fasta, checkIfExists: true), file(params.gtf, checkIfExists: true))
        SNPEFF_ANN(BCFTOOLS_CALL.out.vcf, SNPEFF_BUILD.out.db)
        ch_snpeff_stats = SNPEFF_ANN.out.stats.map { _meta, csv -> csv }
    }

    ch_multiqc_files = FASTQC.out.zip.map { _meta, zip -> zip }
        .mix( FASTP.out.json.map { _meta, json -> json } )
        .mix( SAMTOOLS_INDEX.out.flagstat.map { _meta, flagstat -> flagstat } )
        .mix( BCFTOOLS_CALL.out.stats.map { _meta, stats -> stats } )
        .mix( ch_snpeff_stats )
        .collect()

    MULTIQC(ch_multiqc_files)
}
