#!/bin/bash
export SHOW_DEBUG=1    ## Comment this line to remove @DEBUG statements

###############################################################################
## ISCTE-IUL: Trabalho prático de Sistemas Operativos 2022/2023
##
## Aluno: Nº:  111568     Nome: João Oliveira 
## Nome do Módulo: compra.sh
## Descrição/Explicação do Módulo: 
##          
##          O script começa por verificar se os ficheiros utilizadores.txt e produtos.txt existem, dando erro e terminando caso contrário. de seguida dá cat em produtos.txt seguido de um wc -l de forma a obter o número
##      total de produtos existentes. Após isso faz um ciclo while que corre o número de vezes equivalente à quantidade de produtos. Este ciclo vai buscar a quantidade de um produto, o seu nome e o seu preço, consoante
##      a ordem com que estes aparecem no ficheiro produtos.txt, usando um sed igual, seguido de um cut no qual varia a coluna que pretendemos, guardando essa informção em 3 variáveis distintas. Após isso verifica, se
##      a quantidade de produto é superior a 0, usando o comando echo para escrever na consola o nome e o preço do produto em questão e guarda ainda numa variável o número de vezes que ocorre esta escrita. Quando este 
##      ciclo termina, o script escreve ainda na consola "0: Sair" e "Insira a sua opção: " sendo este segundo escrito usando o comando echo -n que permite que não haja troca de linha no final do comando, lendo depois
##      o input do utilizador. De seguida pede ao utilizador para inserir o seu id, verificando se este se encontra no ficheiro utilizadors.txt através de uma sequencia de comandos grep, cut e grep que permitem isolar
##      o id e o nome através do cut, indo procurar posteriormente o id com o grep e por fim dá cut no nome, permitindo assim obter apenas o utilizador desejado. Caso não houvesse esta isolação, a pass, o nif ou o saldo
##      podiam interferir com os resultados obtidos. Por fim o sript pede ao utilizador pede ao utilizador a sua pass, lendo o input do mesmo. Utiliza um grep e um cut para obter a pass registada em utilizadores.txt
##      utilizando esta para comparar com o input obtido, confirmando se estas são iguais.
##
##          Após esta série de inputs e verificações, o script dois greps seguidos de cut de forma a obter o saldo do utilizador e o preço do produto que este deseja comprar. Verifica ainda se o preço é superior ao
##      saldo, dando erro e terminando caso tal aconteça. Depois subtrai ao saldo o preço e utiliza o comando sed para registar esta atualização no ficheiro utilizadores.txt. De seguida, retira 1 à quantidade do
##      produto selecionado da forma semelhante à anterior, sendo as únicas diferenças a utilização de um grep -n (-n usado para numerar as linhas) para obter o número da linha do produção e uma comparação da quantidade
##      com o preço do produto, de forma a ignorar a primeira aparição desse valor caso estes sejam iguais, tendo em conta que o preço aparece primeiro no ficheiro em questão. Por fim cria uma variável que guarda a data
##      da sua execução e dá grep e cut em produtos.txt obtendo a categoria do produto selecionado, usando o comando echo juntamente com estas duas últimas informações, o nome da escolha e o id do utilizador, para
##      escrever no ficheiro relatorio-compras.txt.
##
##          No final da sua execução verifica se o ficheiro lista-compras-utilizador.txt não existe, criando-o caso não exista, utiliza o comando echo para escrever o nome do utilizador e a data nesse ficheiro e por fim
##      usa o comando awk com a condição '$3 == id' de forma ir buscar apenas as compras efetuadas pelo utilizador em questão, escrevendo essa informação no ficheiro lista-compras-utilizador.txt 
##
###############################################################################

#2.1.1
if [ -f utilizadores.txt ] && [ -f produtos.txt ];then
    ./success 2.1.1
else
    ./error 2.1.1
    exit 1 
fi

i=1
n=1
count=0
n_total_de_produtos=$(cat produtos.txt | wc -l)
while [ $i -lt $n_total_de_produtos ]; do
    qnt_do_produto=$(sed -n ${i}p produtos.txt | cut -d ':' -f4)
    nome_do_produto=$(sed -n ${i}p produtos.txt | cut -d ':' -f1)
    preco_do_produto=$(sed -n ${i}p produtos.txt | cut -d ':' -f3)
    if [ $qnt_do_produto -gt 0 ]; then
        echo "$n: $nome_do_produto: $preco_do_produto EUR"
        count=$((count+1))
        n=$((n+1))
    fi
    i=$((i+1))
    
done
echo "0: Sair" 
echo -n "Insira a sua opção: "
read opcao


#2.1.2


if [ $opcao -ge 0 ] && [ $opcao -le $count ];then
    if [ $opcao -eq 0 ];then
        ./success 2.1.2
        exit 1
    else
        nome_escolha=$(awk -F "[:]" '$4 > 0 {print $1}' produtos.txt | sed -n ${opcao}p)
        ./success 2.1.2 "$nome_escolha"
    fi
else
    ./error 2.1.2
    exit 1
fi

#2.1.3

echo -n "Insira o ID do seu utilizador: "
read id
if cut -d ':' -f1 utilizadores.txt | grep -q $id ;then
    nome=$(cut -d ':' -f1,2 utilizadores.txt | grep $id | cut -d ':' -f2)
    ./success 2.1.3
else
    ./error 2.1.3
    exit 1
fi

#2.1.4

echo -n "Insira a senha do seu utilizador: "
read senha
senha1=$( grep "$nome" utilizadores.txt | cut -d ':' -f3 )
if [ $senha1 == $senha ] ;then
    ./success 2.1.4
else
    ./error 2.1.4
    exit 1
fi

#2.2

#2.2.1

saldo=$(grep "$nome" utilizadores.txt | cut -d ':' -f6)
preco_escolha=$(grep "$nome_escolha" produtos.txt | cut -d ':' -f3)
if [ $saldo -ge $preco_escolha ];then
    ./success 2.2.1 "$preco_escolha" "$saldo"
else
    ./error 2.2.1 "$preco_escolha" "$saldo"
    exit 1
fi

#2.2.2

novo_saldo=$(($saldo-$preco_escolha))
sed -i "${id}s/$saldo/$novo_saldo/" utilizadores.txt
if [ $? -eq 0 ];then
    ./success 2.2.2
else
    ./error 2.2.2
fi

#2.2.3
qnt_escolha=$(grep "$nome_escolha" produtos.txt | cut -d ':' -f4)
nova_qnt=$(($qnt_escolha - 1))
linha=$(grep -n "$nome_escolha" produtos.txt | cut -d ':' -f1)
if [ $preco_escolha -eq $qnt_escolha ];then
    sed -i "${linha}s/$qnt_escolha/$nova_qnt/2" produtos.txt
else
    sed -i "${linha}s/$qnt_escolha/$nova_qnt/" produtos.txt
fi

if [ $? -eq 0 ];then
    ./success 2.2.3
else
    ./error 2.2.3
fi

#2.2.4

categoria=$(grep "$nome_escolha" produtos.txt | cut -d ':' -f2)
data=$(date +%Y-%m-%d)
echo "$nome_escolha:$categoria:$id:$data" >> relatorio_compras.txt
if [ $? -eq 0 ];then
    ./success 2.2.4
else
    ./error 2.2.4
    exit 1
fi

#2.2.5
if [ ! -f lista-compras-utilizador.txt ];then
    touch lista-compras-utilizador.txt
    if [ $? -eq 1 ];then
        ./error 2.2.5
        exit 1
    fi
    echo "**** $data: Compras de $nome ****" > lista-compras-utilizador.txt
    if [ $? -eq 1 ];then
        ./error 2.2.5
        exit 1
    fi
else
    echo "**** $data: Compras de $nome ****" > lista-compras-utilizador.txt
    if [ $? -eq 1 ];then
        ./error 2.2.5
        exit 1
    fi
fi

i=1
d=$(awk -F "[:]" -v id="$id" '$3 == id {print $1 ", " $4}' relatorio_compras.txt) #descobri o -v em https://linuxhint.com/awk_command_variables/
echo "$d" >> lista-compras-utilizador.txt
