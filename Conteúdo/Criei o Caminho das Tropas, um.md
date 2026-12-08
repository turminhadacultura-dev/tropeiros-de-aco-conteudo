```Json
{
  "game_id": "caminho_das_tropas",
  "title": "Caminho das Tropas",
  "target_age": "5-8",
  "acampamentos": [
    {
      "id": 1,
      "title": "A Partida",
      "narration": "Olha só esta imagem! Foi aqui que a viagem começou. Os tropeiros acordavam bem cedinho, quando o céu ainda estava clareando. Eles organizavam tudo e partiam para a estrada. Acho que eu ficaria muito animada para começar uma aventura assim!",
      "challenge": {
        "title": "Preparando a Viagem",
        "instruction": "Antes de começar a viagem, vamos ajudar os tropeiros! Encontre uma sela, uma ferradura e um saco de mantimentos.",
        "type": "find_objects",
        "required_items": [
          "sela",
          "ferradura",
          "saco_de_mantimentos"
        ],
        "required_count": 3
      },
      "completion_text": "Muito bem! Agora você sabe que os tropeiros levavam comida, ferramentas e muitos produtos importantes para outras cidades.",
      "reward": {
        "badge": {
          "id": "ajudante_tropeiro",
          "title": "Ajudante de Tropeiro",
          "icon": "🏇"
        },
        "educational_page": {
          "title": "O que os tropeiros transportavam?",
          "text": "Os tropeiros levavam alimentos, roupas, ferramentas, animais e muitas mercadorias para outras regiões do Brasil."
        }
      }
    },
    {
      "id": 2,
      "title": "Terra Vermelha",
      "narration": "Você percebeu a cor do chão? É uma terra bem vermelha! Quando os tropeiros caminhavam por aqui, a poeira subia e deixava tudo colorido. Imagine quantas pegadas já passaram por este caminho. Agora tem mais uma: a sua!",
      "challenge": {
        "title": "Seguindo Pegadas",
        "instruction": "Veja quantas marcas existem na estrada! Procure 5 pegadas deixadas pelos viajantes.",
        "type": "find_tracks",
        "required_count": 5
      },
      "completion_text": "Excelente trabalho! Os tropeiros caminhavam por muitos quilômetros em estradas parecidas com esta.",
      "reward": {
        "badge": {
          "id": "rastreador_trilha",
          "title": "Rastreador da Trilha",
          "icon": "👣"
        },
        "educational_page": {
          "title": "Como eram as viagens dos tropeiros",
          "text": "As viagens podiam durar muitos dias. Os tropeiros cruzavam campos, florestas e rios para levar produtos entre cidades."
        }
      }
    },
    {
      "id": 3,
      "title": "O Riacho",
      "narration": "Escuta... Está ouvindo a água? Que som gostoso! Os tropeiros adoravam encontrar riachos como este. Era um lugar perfeito para descansar um pouquinho antes de continuar a caminhada.",
      "challenge": {
        "title": "Amigos da Água",
        "instruction": "Os animais gostam de ficar perto da água. Encontre três animais que vivem perto do riacho.",
        "type": "find_animals",
        "required_animals": [
          "sapo",
          "libelula",
          "peixe"
        ]
      },
      "completion_text": "Você conseguiu! Rios e riachos eram paradas importantes para pessoas e animais recuperarem as energias.",
      "reward": {
        "badge": {
          "id": "amigo_dos_rios",
          "title": "Amigo dos Rios",
          "icon": "💧"
        },
        "educational_page": {
          "title": "A importância dos rios",
          "text": "Os rios fornecem água para plantas, animais e pessoas. Eles ajudam a manter a vida na natureza."
        }
      }
    },
    {
      "id": 4,
      "title": "As Araucárias",
      "narration": "Uau! Olhe para o alto! Essas árvores enormes são araucárias. Eu acho que elas parecem gigantes simpáticas observando a floresta. Talvez elas tenham visto muitos tropeiros passando por aqui ao longo dos anos.",
      "challenge": {
        "title": "Caça aos Pinhões",
        "instruction": "As araucárias espalharam pinhões pela floresta. Encontre 5 pinhões.",
        "type": "collect_items",
        "item": "pinhao",
        "required_count": 5
      },
      "completion_text": "Parabéns! Os pinhões são sementes das araucárias. Eles ajudam novas árvores a nascerem.",
      "reward": {
        "badge": {
          "id": "guardiao_araucarias",
          "title": "Guardião das Araucárias",
          "icon": "🌲"
        },
        "educational_page": {
          "title": "O ciclo da araucária",
          "text": "O pinhão é a semente da araucária. Quando encontra um lugar adequado, pode crescer e formar uma nova árvore."
        }
      }
    },
    {
      "id": 5,
      "title": "O Entardecer",
      "narration": "O Sol está mudando de lugar. Está vendo? O céu fica dourado, laranja e depois começa a escurecer devagarinho. É como se a floresta estivesse pintando um novo quadro bem na nossa frente.",
      "challenge": {
        "title": "Observador do Céu",
        "instruction": "Observe a paisagem. Encontre uma nuvem, o Sol e uma araucária gigante.",
        "type": "observe_objects",
        "required_targets": [
          "nuvem",
          "sol",
          "araucaria_gigante"
        ]
      },
      "completion_text": "Muito bem observado! Conforme o Sol muda de posição, o céu ganha cores diferentes.",
      "reward": {
        "badge": {
          "id": "observador_ceu",
          "title": "Observador do Céu",
          "icon": "☀️"
        },
        "educational_page": {
          "title": "Por que o céu muda de cor?",
          "text": "Quando o Sol está se pondo, sua luz atravessa mais atmosfera. Isso faz o céu ficar alaranjado e dourado."
        }
      }
    },
    {
      "id": 6,
      "title": "A Fogueira",
      "narration": "Eu gosto desta parte. Quando chegava a noite, os tropeiros acendiam fogueiras. O fogo aquecia todo mundo e iluminava a escuridão. Aposto que eles contavam histórias bem divertidas enquanto descansavam.",
      "challenge": {
        "title": "Objetos da Fogueira",
        "instruction": "Os tropeiros deixaram alguns objetos por aqui. Encontre uma cuia, um lampião e uma panela.",
        "type": "find_objects",
        "required_items": [
          "cuia",
          "lampiao",
          "panela"
        ]
      },
      "completion_text": "Que bom que encontrou tudo! Depois de um dia de caminhada, os tropeiros descansavam perto da fogueira.",
      "reward": {
        "badge": {
          "id": "contador_historias",
          "title": "Contador de Histórias",
          "icon": "🔥"
        },
        "story_unlock": {
          "title": "História da Fogueira",
          "text": "À noite, os viajantes se reuniam para conversar e compartilhar histórias de outras viagens."
        }
      }
    },
    {
      "id": 7,
      "title": "Continuando a Jornada",
      "narration": "Depois de tanto caminhar, bate um cansaço, né? Mas tudo bem. Às vezes precisamos respirar fundo e dar mais um passo. E depois outro. Assim a gente consegue chegar cada vez mais longe.",
      "challenge": {
        "title": "Escutando a Floresta",
        "instruction": "Pare um instante e escute. Descubra os sons do vento, do grilo e de um pássaro.",
        "type": "identify_sounds",
        "required_sounds": [
          "vento",
          "grilo",
          "passaro"
        ]
      },
      "completion_text": "Seus ouvidos são excelentes! A floresta está cheia de sons especiais.",
      "reward": {
        "badge": {
          "id": "explorador_sons",
          "title": "Explorador de Sons",
          "icon": "👂"
        },
        "sound_album_unlock": true
      }
    },
    {
      "id": 8,
      "title": "Estamos Chegando",
      "narration": "Você sentiu? Parece que o destino está cada vez mais perto. Os tropeiros também ficavam animados quando percebiam que a viagem estava acabando.",
      "challenge": {
        "title": "Seguindo os Sinais",
        "instruction": "Siga os sinais da trilha. Encontre duas pedras empilhadas e um marco antigo.",
        "type": "find_landmarks",
        "required_landmarks": [
          "pedra_empilhada_1",
          "pedra_empilhada_2",
          "marco_antigo"
        ]
      },
      "completion_text": "Ótimo trabalho! Antes dos mapas modernos, os viajantes observavam a natureza para encontrar o caminho.",
      "reward": {
        "badge": {
          "id": "mestre_bussola",
          "title": "Mestre da Bússola",
          "icon": "🧭"
        },
        "educational_page": {
          "title": "Como os viajantes encontravam o caminho",
          "text": "Muitas pessoas usavam montanhas, árvores, rios e estrelas para se orientar."
        }
      }
    },
    {
      "id": 9,
      "title": "A Noite Chegou",
      "narration": "Que lindo! Olhe para o céu. Tem estrelas brilhando por toda parte. A Lua apareceu para iluminar o caminho. E aqueles pontinhos piscando? São vaga-lumes!",
      "challenge": {
        "title": "Explorando o Céu Noturno",
        "instruction": "A noite chegou! Encontre a Lua, o Cruzeiro do Sul e cinco vaga-lumes.",
        "type": "find_night_elements",
        "required_targets": [
          "lua",
          "cruzeiro_do_sul"
        ],
        "required_fireflies": 5
      },
      "completion_text": "Fantástico! As estrelas ajudaram muitas pessoas a viajar durante séculos.",
      "reward": {
        "badge": {
          "id": "explorador_estrelas",
          "title": "Explorador das Estrelas",
          "icon": "⭐"
        },
        "educational_page": {
          "title": "As estrelas e a navegação",
          "text": "Durante muito tempo, viajantes observavam as estrelas para descobrir direções e caminhos."
        }
      }
    },
    {
      "id": 10,
      "title": "Pouso do Iapó",
      "narration": "Conseguimos! Chegamos ao Pouso do Iapó! Depois de uma longa viagem, os tropeiros finalmente podiam descansar.",
      "challenge": {
        "title": "Montando as Memórias",
        "instruction": "Organize as imagens da viagem na ordem em que aconteceram.",
        "type": "sort_images",
        "required_order": [
          1,
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
          10
        ]
      },
      "completion_text": "Você conseguiu completar a jornada! Todas as imagens foram encontradas.",
      "reward": {
        "badge": {
          "id": "tropeiro_mirim",
          "title": "Tropeiro Mirim",
          "icon": "🏆"
        },
        "certificate_unlock": true
      }
    }
  ],
  "final_completion": {
    "title": "Tropeiro Mirim dos Campos Gerais",
    "message": "Uau! Você explorou a floresta, encontrou as obras de arte, aprendeu sobre os tropeiros e descobriu os segredos dos Campos Gerais. Você agora é oficialmente um Tropeiro Mirim dos Campos Gerais!",
    "rewards": [
      "galeria_completa_de_ilustracoes",
      "album_de_animais",
      "album_de_araucarias",
      "todos_os_textos_educativos",
      "album_de_sons",
      "mapa_completo_da_trilha",
      "certificado_digital"
    ]
  }
}
```

