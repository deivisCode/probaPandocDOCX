-- Pasar elementos de Pandoc a súa representación en cadea
local function cadeniza(algo) return pandoc.utils.stringify(algo) end

-- Sobreescribo os Parágrafos. Estou faise re-definindo a función 'Para'. As
-- cousas que se definen dentro execútanse no contexto de cada parágrafo
-- individual. Podemos usar esto para extraer cousas de cada un deles. A
-- maiores, o que devolva esta función vai ser o que se reemplace no AST. Esto
-- pode abusarse algo... pero comentoo ao final
function Para(elemento)

    -- O Termo (poden ser varias palabras) é o primeiro elemento do contido do
    -- parágrafo (que non é máis ca unha lista de cousas), pero só se dito
    -- elemento está en negriña. 'Termo' é un obxeto de tipo Inline
    --[[
        Strong [Str "Lyman,",Space,Str "serie",Space,Str "de"]
        Strong [Str "lambda"]
        Strong [Str "1."]
        Space
        Emph [Str "li\241as",Space,Str "espectrais"]
        Strong [LineBreak]
        Strong [Str "luz,",Space,Str "1."]
        Str "Conxunto"
        Emph [Str "li\241as",Space,Str "espectrais"]
    ]]
    local termo = elemento.content[1].tag == "Strong" and elemento.content[1] or "Termo non en negriña"
    -- Creo unha cadena e quítolle número por si acaso (ás veces o número dunha
    -- definición está xunto ao termo)
    local texto_termo = string.gsub(cadeniza(termo), '%d%.', '')

    -- Pode haber varias definicions.
    local definicions = {}
    -- Os índices (posicións) das definicións dentro dun parágrafo
    local indices = {}

    -- Agora vou iterar polo contido do parágrafo. Chameille 'sub' a cada
    -- sub-elemento (mirade o exemplo de máis arriba)
    for i, sub in ipairs(elemento.content) do
        -- Quero os elementos Inline co tag 'Strong'
        if sub.tag == 'Strong'
            -- Agora estamos so con Strong
            --[[
                    Strong [Str "Lyman,",Space,Str "serie",Space,Str "de"]
                    Strong [Str "lambda"]
                    Strong [Str "1."]
                    Strong [LineBreak]
                    Strong [Str "luz,",Space,Str "1."]
            ]]
            -- Elimino os que conteñen so un 'Linebreak' comprobando se o
            -- último elemento do sub é unha cadea (esto non é moi fiable pera apaña)
            and sub.content[#sub.content].tag == "Str"
            -- Agora temos
            --[[
                    Strong [Str "Lyman,",Space,Str "serie",Space,Str "de"]
                    Strong [Str "lambda"]
                    Strong [Str "1."]
                    Strong [Str "luz,",Space,Str "1."]
            ]]
            -- So interesan os casos con número, o cal estaría ao final
            and string.find(sub.content[#sub.content].text, '%d%.')
            -- Agora temos
            --[[
                    Strong [Str "1."]
                    Strong [Str "luz,",Space,Str "1."]
            ]]
            then
                -- Gardo o índice 'i', que se refire á posición dentro do parágrafo
                table.insert(indices, i)
        end
    end

    -- Se no parágrafo actual varias definicións entón a táboa de índices non
    -- estará baleira
    if next(indices) ~= nil then

        -- Vou querer 'cortar' o contido do parágrafo. Do primeiro índice, ao
        -- segundo, e do segundo ao terceiro, así ata ao final, onde corto do
        -- último índice ata o final do contido. Meto o índice final para poder
        -- facer dito corte
        table.insert(indices, #elemento.content)

        -- E fago os cortes
        for i, indice in ipairs(indices) do

            -- Cando chegamos ao último índice, non se fai nada (é o indice do
            -- final do contido)
            if indice == #elemento.content then break end

            -- Unha definición concreta
            local def = cadeniza({
                -- Que resulta de cortar o parágrafo
                table.unpack(
                    -- Ollo, podería poñer simplemente 'elemento.content'. Esto
                    -- é unha triquiñuela para non ter en conta o primero termo
                    -- (estou probando cousas, igual mellor non facelo así)
                    { table.unpack(elemento.content, 2, #elemento.content) },
                    indices[i],  -- dende aqui
                    indices[i+1] -- ata aqui
                ),
            })
            -- Elimínolle os asteriscos
            def = string.gsub(def, '%*', '')
            -- Gardo a definición
            table.insert(definicions, def)
        end

    -- No resto de casos, a definición é todo menos o primerio elemento do parágrafo
    else
        local def = cadeniza({ table.unpack( elemento.content, 2, #elemento.content ) })
        def = string.gsub(def, '%*', '')
        table.insert(definicions, def )
    end

    -- FICHEIRO DE DATOS
    local f = io.open( "datos.csv", 'a' )

    -- Para cada definicion
    for _, def in ipairs(definicions) do
        -- print("\n" .. texto_termo .. ": " .. cadeniza(def))

        -- Creo unha entrada con TERMO,DEFINICION
        local entrada_definicions = '\n"'..texto_termo..'","'..cadeniza(def)..'"'
        f:write(entrada_definicions)
    end

    f:close()

    -- -- Paseome polos sub-elementos
    -- elemento:walk(
    --     {
    --         Emph = function(elemento)
    --             table.insert(relacionadas, cadeniza(elemento))
    --         end,
    --         Str = function(elemento)
    --             if string.sub(elemento.text, 1, 1) == '*' and elemento.text ~= '*' then
    --                 table.insert(relacionadas, cadeniza(elemento))
    --             end
    --         end
    --     }
    -- )

    return nil -- Devolvo nil, polo que o AST non se modifica

end
