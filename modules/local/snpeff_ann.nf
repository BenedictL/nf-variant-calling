process SNPEFF_ANN {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/snpeff:5.2--hdfd78af_1'

    publishDir "${params.outdir}/annotation", mode: 'copy'

    input:
    tuple val(meta), path(vcf), path(tbi)
    path db

    output:
    tuple val(meta), path("*.ann.vcf")  , emit: vcf
    tuple val(meta), path("*.snpeff.csv"), emit: stats

    script:
    """
    snpEff -Xmx${(task.memory.toMega() * 0.8) as int}m ann \\
        -config ${db}/snpEff.config -dataDir "\$PWD/${db}/data" \\
        -noLog -csvStats ${meta.id}.snpeff.csv \\
        genome ${vcf} > ${meta.id}.ann.vcf
    """

    stub:
    """
    touch ${meta.id}.ann.vcf ${meta.id}.snpeff.csv
    """
}
