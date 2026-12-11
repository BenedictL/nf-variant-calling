// Soft-clip PCR primer bases, so primer sequence is not read as sample sequence.
process IVAR_TRIM {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/ivar:1.4.3--h43eeafb_0'

    publishDir "${params.outdir}/primer_trim", mode: 'copy', pattern: '*.log'

    input:
    tuple val(meta), path(bam)
    path primer_bed

    output:
    tuple val(meta), path("*.trimmed.bam"), emit: bam
    tuple val(meta), path("*.ivar.log")   , emit: log

    script:
    // -e keeps reads that have no primer; without it ivar drops them
    """
    set -o pipefail
    samtools index ${bam}
    ivar trim -i ${bam} -b ${primer_bed} -p unsorted -e > ${meta.id}.ivar.log 2>&1
    samtools sort -@ ${task.cpus} -o ${meta.id}.trimmed.bam unsorted.bam
    """

    stub:
    """
    touch ${meta.id}.trimmed.bam ${meta.id}.ivar.log
    """
}
