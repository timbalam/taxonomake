import os.path
import os
import importlib.resources
import polars as pl

import taxonomake.modules.scripts
import taxonomake.modules
from taxonomake.modules.scripts.simulate_art import (
    _make_absolute,
    read_genomes_list
)

def get_script(*path):
    with importlib.resources.path(taxonomake.modules.scripts, *path) as fspath:
        ret = str(fspath)
    return ret

with importlib.resources.path(taxonomake.modules, "pixi.toml") as fspath:
    MANIFEST_PATH = str(fspath)
#SIM_SCRIPTS_DIR = importlib.resources.fios.path.join(os.path.dirname(os.path.dirname(os.path.abspath(workflow.snakefile))), 'scripts')
#MANIFEST_PATH = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(workflow.snakefile))), 'pixi.toml')

def _make_absolute_if_path(dir, path):
    return _make_absolute(dir, path) if os.path.dirname(path) != "" else path

def config_dir(config):
    return os.path.dirname(config["configfilepath"])

def _config_samples(config):
    return (
        read_samples(_make_absolute(config_dir(config), config["samples"]))
        if type(config["samples"]) is str
        else config["samples"]
    )

def config_samples_has_coverages(config):
    return "coverages" in _config_samples(config)

def config_sample_reads1(config):
    return [_make_absolute(config_dir(config), s) for s in _config_samples(config)["reads1"]]

def config_sample_reads2(config):
    return [_make_absolute(config_dir(config), s) for s in _config_samples(config)["reads2"]]

def config_sample_names(config):
    return _config_samples(config)["names"]

def config_truths(config):
    return [_make_absolute(config_dir(config), s) for s in _config_samples(config)["truths"]]

def config_coverages(config):
    return [_make_absolute(config_dir(config), s) for s in _config_samples(config)["coverages"]]

def config_genomes_list(config):
    return config_genomes_lists(config)["user"]

def config_accession_genomes_list(config):
    return config_genomes_lists(config)["accession"]

def config_has_accession_genomes_list(config):
    return "genomes_list" in config and type(config["genomes_list"]) is not str and "accession" in config["genomes_list"]

def config_taxon_genomes_list(config):
    return config_genomes_lists(config)["taxon"]

def config_has_taxon_genomes_list(config):
    return "genomes_list" in config and type(config["genomes_list"]) is not str and "taxon" in config["genomes_list"]

def config_virus_accession_genomes_list(config):
    return config_genomes_lists(config)["virus_accession"]

def config_has_virus_accession_genomes_list(config):
    return "genomes_list" in config and type(config["genomes_list"]) is not str and "virus_accession" in config["genomes_list"]

def config_genomes_lists(config):
    dict = (
        {"user": config["genomes_list"]}
        if type(config["genomes_list"]) is str
        else config["genomes_list"]
    )
    return {k: _make_absolute(config_dir(config), v) for k, v in dict.items()}

def config_taxonomy(config):
    return _make_absolute(config_dir(config), config["taxonomy"])

def config_readsim_bin(config):
    return _make_absolute_if_path(config_dir(config), config["readsim"]["binary"])

def config_classify_dir(config, *paths):
    return _make_absolute(config_dir(config), config["classify"]["directory"], *paths)

def config_classify_data(config):
    return (
        _make_absolute(config_dir(config), config["classify"]["data"])
        if "data" in config["classify"]
        else os.envrion["GTDBTK_DATA_PATH"]
    )

def config_classify_tool(config):
    return config["classify"]["tool"]

def config_classify_gtdbtk_release(config):
    return config["classify"]["release"]

def config_has_classify_data(config):
    return "classify" in config and "data" in config["classify"]

def config_has_classify_gtdbtk(config):
    return "classify" in config and config["classify"]["tool"] == "gtdbtk"

def read_samples(path):
    dir = os.path.dirname(path)
    return (
        pl.read_csv(path, separator = '\t')
        .with_columns(
            pl.col("reads1", "reads2", "truths", "coverages")
            .map_elements(lambda path: _make_absolute(dir, path))
        )
        .to_dict(as_series = False)
    )

def ncbi_names_from_genomes_list(file):
    df = (
        read_genomes_list(file)
        .with_columns(
        download = pl.lit("ncbi_dataset_") + pl.col("otu").cast(pl.String())
          + pl.lit("/ncbi_dataset/data/")
        )
    )
    return { "path": df["path"].to_list(), "download": df["download"].to_list() }