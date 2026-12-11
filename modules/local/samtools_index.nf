process SAMTOOLS_INDEX {
    tag "${meta.id}"
    label 'process_single'
    container 'quay.io/biocontainers/samtools:1.20--h50ea8bc_0'

    publishDir "${params.outdir}/alignment", mode: 'copy'

    input:
    tuple val(meta), path(bam)

    output:
    tuple val(meta), path(bam), path("*.bai"), emit: bam_bai
    tuple val(meta), path("*.flagstat")      , emit: flagstat

    script:
    """
    samtools index ${bam}
    samtools flagstat ${bam} > ${meta.id}.flagstat
    """

    stub:
    """
    touch ${bam}.bai ${meta.id}.flagstat
    """
}
