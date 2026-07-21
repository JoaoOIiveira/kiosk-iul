#!/bin/bash
export SHOW_DEBUG=1    ## Comment this line to remove @DEBUG statements

###############################################################################
## ISCTE-IUL: Trabalho prático de Sistemas Operativos 2022/2023
##
## Aluno: Nº: 111568      Nome: Joao Oliveira 
## Nome do Módulo: refill.sh
## Descrição/Explicação do Módulo: 
##
##          Este script começa por verificar a existência dos ficheiros produtos.txt e reposicao.txt, dando erro e terminando caso estes não existam. Depois, atráves do comando -s reposicao.txt, verifica se o ficheiro
##      em questão não está vazio, entrando num ciclo while que verifica, usando um sed seguido de um cut, se todos os caracteres da terceira coluna de cada linha do ficheiro reposicao.txt se aproximam de um digito. Após
##      cria o ficheiro produtos-em-falta.txt, dando erro e terminando caso haja algum probelma na sua criação. De seguida, usa o comando cat seguido de wc -l para contar as linhas do ficheiro produtos.txt e guarda ainda
##      numa variável a data da sua execução. Depois através de seds e cuts vai buscar o stock máximo e o stock atual e calcula o stock que falta subtraindo o máximo pelo atual. Após isso, verifica se o resultado da
##      operação anterior foi diferente de 0, caso isto aconteça escreve no ficheiro produtos-em-falta.txt o resultado da operação.
##          Por fim substui linha por linha (através de um ciclo while) o stock atual pelo stock máximo através do comando sed
##      
###############################################################################

#3.1.1

if [ -f produtos.txt ] && [ -f reposicao.txt ];then
    ./success 3.1.1
else
    ./error 3.1.1
    exit 1
fi

#3.1.2

i=1
a=$(cat reposicao.txt | wc -l)
if [ -s reposicao.txt ];then
    while [ $i -le $a ];do
        nome_produto=$(sed -n ${i}p reposicao.txt | cut -d ':' -f1)
        itens_a_adcionar=$(sed -n ${i}p reposicao.txt | cut -d ':' -f3)
        if [[ ! "$itens_a_adcionar" =~ ^[0-9]+$ ]];then
            ./error 3.1.2 "$nome_produto"
            exit 1
        fi
        i=$((i+1))
        done
else
    ./error 3.1.2
    exit 1
fi
./success 3.1.2

#3.2.1


touch produtos-em-falta.txt
if [ $? -eq 1 ];then
    ./error 3.2.1
    exit 1
fi

i=1
b=$(cat produtos.txt | wc -l)
data=$(date +%Y-%m-%d)
echo "**** Produtos em falta em $data ****" > produtos-em-falta.txt
if [ $? -eq 1 ];then
    ./error 3.2.1
    exit 1
fi
while [ $i -le $b ];do
    stock_max=$(sed -n ${i}p produtos.txt | cut -d ':' -f5)
    stock_atual=$(sed -n ${i}p produtos.txt | cut -d ':' -f4)
    stock_rep=$(($stock_max - $stock_atual))
    if [ ! $stock_rep -eq 0 ];then
        produto=$(cat produtos.txt | sed -n ${i}p | cut -d ':' -f1)
        echo "$produto: $stock_rep unidades" >> produtos-em-falta.txt
    fi
    i=$((i+1))
done
./success 3.2.1

#3.2.2

i=1
l=$(cat reposicao.txt | wc -l)
while [ $i -le $l ];do
    prod=$(cat reposicao.txt | sed -n ${i}p | cut -d ':' -f1)
    if grep -q "$prod" produtos.txt;then
        prod_rep=$(sed -n ${i}p reposicao.txt | cut -d ':' -f3)
        prod_max=$(grep "$prod" produtos.txt | cut -d ':' -f5)
        preco=$(grep "$prod" produtos.txt | cut -d ':' -f3)
        qnt=$(grep "$prod" produtos.txt | cut -d ':' -f4)
        prod_at=$(($prod_rep+$qnt))
        if [ $preco -eq $qnt ];then
            if [ $prod_at -gt $prod_max ];then
                sed -i "${i}s/$qnt/$prod_max/2" produtos.txt
            else
                sed -i "${i}s/$qnt/$prod_at/2" produtos.txt
            fi    
        else
            if [ $prod_at -gt $prod_max ];then
                sed -i "${i}s/$qnt/$prod_max/" produtos.txt
            else
                sed -i "${i}s/$qnt/$prod_at/" produtos.txt
            fi
        fi
    fi
    i=$((i+1))
done
./success 3.2.2