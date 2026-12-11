# use jq to turn pueue status -j output into grouped counts of states
# requires jq 1.6 or newer
#
# usage: pueue status -j | jq -r -f <path_for_this_script>

# ANSI color functions
def _ansi_bright($c): tostring | "\u001b[\($c);1m\(.)\u001b[0m";
def red:    _ansi_bright(31);
def green:  _ansi_bright(32);
def yellow: _ansi_bright(33);
def cyan:   _ansi_bright(36);
def white:  _ansi_bright(37);

# Pueue encodes enum variants as strings or single-key objects.
def variant_name:
    if type == "object" then keys_unsorted[0]
    else .
    end;

def styled_result:
    variant_name
    | if . == "Success" then green
      elif . == "FailedToSpawn" then "Failed to spawn" | red
      elif . == "DependencyFailed" then "Dependency failed" | red
      else red
      end;

def styled_status:
    if type == "object" and has("Done") then
        # Pueue 4 nests the result. Older versions store it directly under Done.
        (.Done | if type == "object" and has("result") then .result else . end)
        | styled_result
    else
        variant_name
        | if . == "Running" then green
          elif . == "Paused" or . == "Locked" then white
          else yellow
          end
    end;

# Main filter
[.tasks[] | {"status": .status | styled_status, "group": .group | cyan}]
| [group_by(.)[] | {"group": .[0].group, "status": .[0].status, "count": length}]
| [
    group_by(.group)[]
    | (map("  \(.status): \(.count)") | join("\n")) as $result
    | "\(.[0].group): \(map(.count) | add) tasks\n\($result)"
]
| join("\n\n")
