#!/bin/bash

# Diretórios a serem criados no sistema
declare -r system_Dir=("publico" "adm" "ven" "sec")

# Grupos a serem criados no sistema
declare -r system_Groups=("GRP_ADM" "GRP_VEN" "GRP_SEC")

## Para cada grupo a ser criado crie uma variável de usuários

declare -r users_ADM=("carlos" "maria" "joao")

declare -r users_VEN=("debora" "sebastiana" "roberto")

declare -r users_SEC=("josefina" "amanda" "rogerio")

declare -r system_AllUsers=(${system_AdmUsers[@]} ${system_VenUsers[@]} ${system_SecUsers[@]})

echo "Limpando e criando diretórios definidos.."
for d in ${system_Dir[@]}; do
  rm -rf /$d
  mkdir /$d
  if [ "$d" == "publico" ]; then
    chown root /$d
    chmod 777 /$d
  fi
done

echo "Limpando e criando grupos e usuários definidos.."
for g in ${system_Groups[@]}; do
  if [ $(grep -c $g /etc/group) -ge 1 ]; then
    groupdel -f $g
  fi
  groupadd $g

  varUserGroup="users_$(echo "$g" | cut -d '_' -f2)"
  eval "arrayUserGroup=(\"\${${varUserGroup}[@]}\")"

  for u in ${arrayUserGroup[@]}; do 
    if [ $(grep -c $u /etc/passwd) -ge 1 ]; then
      userdel -r -f $u
  fi
  useradd $u -m -s /bin/bash -p $(openssl passwd -5 Senha123) -g "$g"
  passwd $u -e -q
  done

  varGroupDir="/$(echo "$g" | cut -d '_' -f2 | tr '[:upper:]' '[:lower:]')"
  chmod 770 ${varGroupDir}
  chown root:"$g" /"${varGroupDir}"
done

echo "Processo concluido com sucesso!"