nextflow run main.nf --download false --benchmark_id 4 --adapter AGATCGGAAGAGC --min_count 10
rm -r work/
rm -r .nextflow*

nextflow run main.nf --download false --benchmark_id 5 --min_count 20
rm -r work/
rm -r .nextflow*

nextflow run main.nf --download false --benchmark_id 6 --adapter AGATCGGAAGAGC --min_count 20
rm -r work/
rm -r .nextflow*