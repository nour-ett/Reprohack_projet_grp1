FROM condaforge/miniforge3:24.9.2-0
RUN conda install -y \
    -c conda-forge \
    -c bioconda \
    samtools=1.21 \
    && conda clean -afy

ENV PATH="/opt/conda/bin:${PATH}"

WORKDIR /data

CMD ["samtools"]
