extends Node
## Обёртка над tr(). Пока просто возвращает ключ, локализация появится позже.

func t(key: String) -> String:
	return tr(key)

func tf(key: String, args: Array) -> String:
	var fmt := tr(key)
	var out := ""
	var i := 0
	var ai := 0
	while i < fmt.length():
		if i + 1 < fmt.length() and fmt[i] == "%" and ai < args.size():
			var c := fmt[i + 1]
			if c == "d" or c == "s":
				out += str(args[ai])
				ai += 1
				i += 2
				continue
		out += fmt[i]
		i += 1
	return out
