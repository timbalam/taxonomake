from taxonomake.modules.common import (
    config_virus_accession_genomes_list,
    ncbi_names_from_genomes_list,
    MANIFEST_PATH,
    get_script
)

pathvars:
    type = "virus_accession",
    type_plural = "virus_accessions"

checkpoint virus_accessions_to_download:
    input:
        genomes_list=config_virus_accession_genomes_list(config)
    output:
        directory("per_otu")
    localrule: True
    shell: "(mkdir per_otu || true) && "
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel --col-sep '\\t' touch per_otu/{{1}}.txt :::: {input.genomes_list}"

def virus_accession_genomes_ncbi_names_input(wildcards):
    return {
        'path': config_virus_accession_genomes_list(config),
        'download': ncbi_names_from_genomes_list(checkpoints.virus_accessions_to_download.get().output["genomes_list"])["download"]
    }

rule download_virus_accession_genomes:
    input:
        #genomes_list = config_virus_accession_genomes_list(config),
        #download = ncbi_names_from_genomes_list(config_virus_accession_genomes_list(config))["download"]
        unpack(virus_accession_genomes_ncbi_names_input)
    output:
        done = touch("<type>_genomes-download.done")
    params:
        path = lambda wildcards, input: ncbi_names_from_genomes_list(input.genomes_list)["path"]
    log:
        "logs/<type>_genomes-download.log"
    shell:
        "{{ " 
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel --col-sep '\\t' dirname {{}} ::: {params.path} | "
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel mkdir -p;  " 
        "}} && " 
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel --col-sep '\\t' mv {{1}}/*.fna {{2}} ::: {input.download} :::+ {params.path} &> {log}"

rule extract_a_virus_accession_genome:
    input:
        zip = "ncbi_dataset_{otu}.zip",
        dir = lambda wildcards: f"ncbi_dataset_{wildcards.otu}"
    output:
        directory("per_otu/{otu}/ncbi_dataset/data/")
    log:
        "logs/<type>_genomes_{otu}-extract.log"
    params:
    shell:
        "rm -r {params.dir}/{{ncbi_dataset,README.md,md5sum.txt}} || true; "
        "unzip {input.zip} -d {params.dir} &> {log}"

rule download_a_virus_accession_genome:
    output:
        "ncbi_dataset_{otu}.zip"
    log:
        "logs/<type>_genomes_{otu}-download.log"
    localrule: True
    params:
        download_opts = "virus genome accession "
    shell:
        f"pixi run --manifest-path {MANIFEST_PATH} -e datasets "
        "datasets download {params.download_opts} --filename {output[0]} {wildcards.otu} &> {log}"
