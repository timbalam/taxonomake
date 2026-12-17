from taxonomake.modules.common import (
    config_taxon_genomes_list,
    get_script
)

module common_genomes_list:
    snakefile: "common_genomes_list.smk"
    config: config

pathvars:
    type = "taxon",
    type_plural = "taxons"

rule download_taxon_genomes:
    input:
        ncbi_ids="ncbi/genome_<type_plural>.txt",
        ncbi_names="ncbi/<type>_genome_ncbi_names.tsv"
    output:
        done=touch("<type>_genomes-download.done")
    log:
        "logs/<type>_genomes-download.log"
    localrule: True
    params:
        download_opts = "genome taxon --assembly-level complete"
    shell:
        "if test -s {input.ncbi_ids}; then " \
        f"pixi run --manifest-path {MANIFEST_PATH} -e datasets " \
        "datasets download {params.download_opts} --inputfile {input.ncbi_ids} && " \
        "{{ rm -r ncbi_dataset README.md md5sum.txt; unzip ncbi_dataset.zip; }} && " \
        "{{ " \
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " \
        "parallel --col-sep '\\t' dirname {{2}} :::: {input.ncbi_names} | "
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " \
        "parallel mkdir -p;  " \
        "}} && " \
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " \
        "parallel --col-sep '\\t' mv {{1}}/*.fna {{2}} :::: {input.ncbi_names}; " \
        "fi &> {log}"

rule taxons_to_download:
    input:
        genomes_list=config_taxon_genomes_list(config)
    output:
        ncbi_ids="ncbi/genome_<type_plural>.txt",
        ncbi_names="ncbi/<type>_genome_ncbi_names.tsv"
    localrule: True
    script:
        get_script("genomes_to_download.py")
