from taxonomake.modules.common import MANIFEST_PATH

rule download_genomes:
    log:
        "logs/<type>_genomes-download.log"
    localrule: True
    shell:
        "{{ " 
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel --col-sep '\\t' dirname {{}} ::: {output.path} | "
        "uniq | "
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel mkdir -p {{}} '||' true;  " 
        "}} && " 
        f"pixi run --manifest-path {MANIFEST_PATH} -e parallel " 
        "parallel --col-sep '\\t' cp {{1}} {{2}} ::: {params.fna} :::+ {output.path} &> {log}"

rule extract_a_genome:
    input:
        zip = "<type>_ncbi_dataset_{otu}.zip"
    output:
        directory("<type>_per_otu/{otu}")
    wildcard_constraints:
        otu="[^/]+"
    log:
        "logs/<type>_genomes_{otu}-extract.log"
    shell:
        "rm -r {output[0]}/{{ncbi_dataset,README.md,md5sum.txt}} || true; "
        "unzip {input.zip} -d {output[0]} &> {log}"

rule download_a_genome:
    output:
        "<type>_ncbi_dataset_{otu}.zip"
    log:
        "logs/<type>_genomes_{otu}-download.log"
    localrule: True
    shell:
        f"pixi run --manifest-path {MANIFEST_PATH} -e datasets "
        "datasets download {params.download_opts} --filename {output[0]} {wildcards.otu} &> {log}"
