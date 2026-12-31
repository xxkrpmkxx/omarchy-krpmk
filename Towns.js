.pragma library

// What the app answers is made of headlines and posts by strangers: only short, plain strings are taken from it.
function plain(value, most) {
  if (typeof value !== "string") return ""
  var text = value.replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2066-\u2069]+/g, " ").replace(/\s+/g, " ").trim()
  return text.length > most ? text.slice(0, most - 1).trim() + "…" : text
}

// The watched towns, or null when it isn't the app that answered.
function read(answer) {
  var list
  try { list = JSON.parse(answer) } catch (e) { return null }
  if (!Array.isArray(list)) return null
  var towns = []
  for (var i = 0; i < list.length && towns.length < 6; i++) {
    var name = plain(list[i] && list[i].name, 40)
    if (!name) continue
    var fresh = Number(list[i].fresh)
    towns.push({ name: name, latest: plain(list[i].latest, 140), fresh: isFinite(fresh) && fresh > 0 ? Math.min(9999, Math.floor(fresh)) : 0 })
  }
  return towns
}
