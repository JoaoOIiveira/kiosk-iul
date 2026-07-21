#!/bin/bash
export SHOW_DEBUG=1    ## Comment this line to remove @DEBUG statements

###############################################################################
## ISCTE-IUL: Trabalho prático de Sistemas Operativos 2022/2023
##
## Aluno: Nº: 111568      Nome: João Oliveira 
## Nome do Módulo: stats.sh
## Descrição/Explicação do Módulo: 
##
##          O script começa por fazer verificações aos argumentos dados, dando error e saindo caso esses sejam inválidos. Independentemente de qual a opção escolhida o script verificará se os ficheiros necessários para
##      existem e se é possível fazer a sua leitura/escrita.
##          Para a opção listar o script faz um ciclo while que corre consoante o número de linhas do ficheiro utilizadores.txt, isto é, corre até ter verificado todos os utilizadores. Durante a execução deste ciclo,
##      vão ser guardadas o nome e a quantidade de compras em duas variáveis, sendo a primeira obtida através do comando awk com a condição '$1 == id', ou seja, se a primeira coluna corresponder ao id que é obtido
##      através de cada ciclo do while (incrementação da variável i), já a segunda é obtida através de um cat e um cut que permitem isolar a terçeira coluna do ficheiro relatorio-compras.txt (corresponde ao id da compra)
##      seguido ainda de um grep do id do ciclo while e um wc -l, permitindo assim obter o número total de compras que o utilizador em questão já fez. Após ter sido obtido essas informações, estas vão ser escritas através
##      do comando echo no ficheiro stats.txt. No final ainda é executado um sort com os comandos -t (define o delimitador de colunas), -k (coluna desejada), -Vr (procura números no texto e organiza-os por ordem
##      descrescente), -o (especifica o output), fazendo com que o ficheiro stats.txt fique organizado por ordem decrescente do número de compras dos utilizadores.
##          A opção popular funciona de forma bastante semelhante à anterior. A primeira diferença é que a variável que guardava o nome do utilizador vai passar a guardar o nome do produto, para isso o comando awk é 
##      utilizado de uma maneira um pouco diferente. Este utiliza a condição 'NR == ${i}' (que serve para imprimir uma linha de cada vez) seguido de um cut obtendo assim o nome do produto. A número de vezes que esse 
##      produto foi comprado é obtido através de um grep da string obtida no comando anterior seguido do comando wc -l. Depois verifica se o nome do produto não se encontra no ficheiro, caso essa condição se verifique
##      escreve no ficheiro stats.txt o nome e a número de vezes que o produto foi comprado. Por fim utiliza o mesmo sort da opção anterior, mas antes de utilizar o comando echo, guarda numa variável as -n primeiras linhas
##      definidas pelo segundo argumento e só depois dá echo no conteúdo dessa variável.
##          A opção histograma é praticamente igual à anterior sendo as únicas diferenças a coluna cortada no comando cut que está a seguir ao awk, obtendo a categoria em vez do nome do produto, a existência de um ciclo
##      adcional que incrementa uma variável que contem um '*' consoante o número de compras efetuadas, a inexistência do sort, visto que não é necessário e um variável que guarda o resultado do comando column -t
##      comando este que permite alinhar as colunas (descobri este comando em https://stackoverflow.com/questions/6602732/how-can-i-align-the-columns-of-a-space-separated-table-in-bash )
##       
##
###############################################################################

#4.1.1

if [ $# -gt 2 ]; then
    ./error 4.1.1
else
    if [ $# -eq 1 ];then
        if [ "$1" == "histograma" ] || [ "$1" == "listar" ];then
            ./success 4.1.1
        else
            ./error 4.1.1
            exit 1
        fi
    else
        if [ "$1" == "popular" ] && [[ "$2" =~ ^[0-9]+$ ]];then
            ./success 4.1.1
        else
            ./error 4.1.1
            exit 1
        fi
    fi
fi

#4.2.1

if [ "$1" == "listar" ];then
    if [ ! -f stats.txt ];then
        touch stats.txt
        if [ $? -eq 1 ];then
            ./error 4.2.1
            exit 1
        fi
    else
        echo "" > stats.txt
    fi
    i=1
    if [ ! -f utilizadores.txt ] && [ ! -f relatorio_compras.txt ];then
        ./error 4.2.1
        exit 1
    fi
    a=$(cat utilizadores.txt | wc -l)
    if [ $? -eq 1 ];then
        ./error 4.2.1
        exit 1
    fi
    while [ "$i" -le "$a" ];do
        if cat relatorio_compras.txt | cut -d ':' -f3 | grep -q "$i" ;then
            nome=$(awk -F "[:]" -v id="$i" '$1 == id {print $2}' utilizadores.txt)
            num_comp=$(cat relatorio_compras.txt | cut -d ':' -f3 | grep "$i" | wc -l)
            if [ $? -eq 1 ];then
                ./error 4.2.1
                exit 1
            fi
            if [ "$num_comp" -gt 1 ];then
                echo "$nome: $num_comp compras" >> stats.txt
            else
                echo "$nome: $num_comp compra" >> stats.txt
            fi
        fi
        i=$((i+1))
    done
    sort -t ':' -k 2 -Vr stats.txt -o stats.txt
    ./success 4.2.1
fi


#4.2.2

if [ "$1" == "popular" ];then
    if [ ! -f stats.txt ];then
        touch stats.txt
        if [ $? -eq 1 ];then
            ./error 4.2.2
            exit 1
        fi
    else
        echo "" > stats.txt
    fi
    i=1
    a=$(cat relatorio_compras.txt | wc -l)
    if [ $? -eq 1 ];then
        ./error 4.2.2
        exit 1
    fi
    while [ "$i" -le "$a" ];do
        nome=$(awk "NR == ${i}" relatorio_compras.txt | cut -d ':' -f1)
        num_comp=$(grep "$nome" relatorio_compras.txt | wc -l)
        if ! grep -q "$nome" stats.txt ;then
            if [ "$num_comp" -gt 1 ];then
                echo "$nome: $num_comp compras" >> stats.txt
            else
                echo "$nome: $num_comp compra" >> stats.txt
            fi
        fi
        i=$((i+1))
    done
    sort -t ':' -k 2 -Vr stats.txt -o stats.txt
    primeiras=$(head -n "$2" stats.txt)
    echo "$primeiras" > stats.txt
    ./success 4.2.2
else
    ./error
fi



#4.2.3

if [ "$1" == "histograma" ];then
    if [ ! -f stats.txt ];then
        touch stats.txt
        if [ $? -eq 1 ];then
            ./error 4.2.1
            exit 1
        fi
    else
        echo "" > stats.txt
    fi
    i=1
    a=$(cat relatorio_compras.txt | wc -l)
    if [ $? -eq 1 ];then
        ./error 4.2.1
        exit 1
    fi
    while [ "$i" -le "$a" ];do
        categoria=$(awk "NR == ${i}" relatorio_compras.txt | cut -d ':' -f2)
        num_categoria=$(grep "$categoria" relatorio_compras.txt | wc -l)
        n='*'
        if ! grep -q "$categoria" stats.txt ;then
            num=1
            while [ "$num" -lt "$num_categoria" ];do
                n+='*'
                num=$((num+1))
            done
            echo "$categoria   $n" >> stats.txt
        fi
        i=$((i+1))
    done
    alinhado=$(column -t stats.txt) 
    echo "$alinhado" > stats.txt
    ./success 4.2.3
fi