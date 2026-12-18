'use strict';

// Full DarkDex MCP tool definitions (JSON Schema for MCP tools/list)
const TOOLS = [
  {
    name: 'ping',
    description: 'Check DarkDex MCP bridge health, connected Roblox clients, active client metadata, and active permission preset.',
    inputSchema: {
      type: 'object',
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: 'list_clients',
    description: 'List all live Roblox clients currently connected to the DarkDex MCP bridge (placeId, username, executor, transport, permission preset).',
    inputSchema: {
      type: 'object',
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: 'set_active_client',
    description: 'Select which connected Roblox client subsequent DarkDex MCP calls target when multiple Roblox instances are open.',
    inputSchema: {
      type: 'object',
      properties: {
        clientId: { type: 'string', description: 'The clientId returned by list_clients.' },
      },
      required: ['clientId'],
      additionalProperties: false,
    },
  },
  {
    name: 'get_permissions',
    description: 'Read the active Roblox client\'s DarkDex Settings -> MCP Bridge permission preset and granular flags.',
    inputSchema: {
      type: 'object',
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: 'get_game_info',
    description: 'Get live Roblox session info: PlaceId, UniverseId, JobId, LocalPlayer details, position, player count, memory usage, executor, and DarkDex version.',
    inputSchema: {
      type: 'object',
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: 'get_descendants_tree',
    description: 'Inspect the Roblox DataModel instance hierarchy starting at a dot-separated path (e.g. "game.Workspace", "game.ReplicatedStorage").',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Instance path (default: "game").' },
        depth: { type: 'integer', minimum: 1, maximum: 8, description: 'Max recursion depth (default: 2).' },
        maxNodes: { type: 'integer', minimum: 1, maximum: 2000, description: 'Max total nodes returned (default: 250).' },
        classFilter: { type: 'string', description: 'Optional ClassName filter (IsA match).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'search_instances',
    description: 'Search descendants under a root instance by name substring, ClassName (IsA), CollectionService tag, or Attribute name.',
    inputSchema: {
      type: 'object',
      properties: {
        root: { type: 'string', description: 'Root path to search under (default: "game").' },
        name: { type: 'string', description: 'Case-insensitive substring match against Instance.Name.' },
        className: { type: 'string', description: 'Roblox ClassName filter using IsA().' },
        tag: { type: 'string', description: 'CollectionService tag filter.' },
        attribute: { type: 'string', description: 'Require this Attribute name to exist.' },
        limit: { type: 'integer', minimum: 1, maximum: 500, description: 'Max results (default: 80).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'get_instance_properties',
    description: 'Dump all scriptable properties, attributes, and CollectionService tags of a Roblox instance using DarkDex\'s live Reflection API.',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path (e.g. "game.StarterGui").' },
        filter: { type: 'string', description: 'Optional case-insensitive property name filter.' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'get_property',
    description: 'Read a single property or attribute value from a Roblox instance.',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path.' },
        property: { type: 'string', description: 'Property or attribute name.' },
        isAttribute: { type: 'boolean', description: 'Set true to read an Instance Attribute instead of a property.' },
      },
      required: ['path', 'property'],
      additionalProperties: false,
    },
  },
  {
    name: 'list_players',
    description: 'List all players in the current server with UserId, DisplayName, Team, character health, and world position.',
    inputSchema: {
      type: 'object',
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: 'get_nil_instances',
    description: 'Inspect parentless (nil-parented) instances via getnilinstances(), optionally filtered by name or class.',
    inputSchema: {
      type: 'object',
      properties: {
        name: { type: 'string', description: 'Optional name substring filter.' },
        className: { type: 'string', description: 'Optional ClassName IsA filter.' },
        limit: { type: 'integer', minimum: 1, maximum: 500, description: 'Max results (default: 100).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'get_tagged',
    description: 'List all instances carrying a given CollectionService tag.',
    inputSchema: {
      type: 'object',
      properties: {
        tag: { type: 'string', description: 'CollectionService tag name.' },
        limit: { type: 'integer', minimum: 1, maximum: 500, description: 'Max results (default: 100).' },
      },
      required: ['tag'],
      additionalProperties: false,
    },
  },
  {
    name: 'dump_visible_ui',
    description: 'Inspect visible buttons, labels, and text boxes in PlayerGui (or a specific GUI container path) with text and screen coordinates.',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Optional GUI container path (defaults to LocalPlayer.PlayerGui).' },
        limit: { type: 'integer', minimum: 1, maximum: 400, description: 'Max visible elements to return (default: 120).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'get_selected',
    description: 'Return the instance(s) currently selected by the user inside DarkDex Explorer.',
    inputSchema: {
      type: 'object',
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: 'select_instance',
    description: 'Select and scroll to an instance inside DarkDex Explorer (updates Properties panel live).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path to select in DarkDex.' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'get_console_output',
    description: 'Read recent Roblox console / LogService output lines, with optional text filter.',
    inputSchema: {
      type: 'object',
      properties: {
        limit: { type: 'integer', minimum: 1, maximum: 300, description: 'Max lines to return (default: 60).' },
        filter: { type: 'string', description: 'Optional case-insensitive substring filter.' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'profile_frames',
    description: 'Measure real client FPS, average frame time, worst frame time, and slow frame count over a sampling window.',
    inputSchema: {
      type: 'object',
      properties: {
        durationMs: { type: 'integer', minimum: 200, maximum: 5000, description: 'Sampling duration in milliseconds (default: 1000).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'search_scripts',
    description: 'Find LocalScripts, ModuleScripts, and Scripts under a root instance (requires Decompile permission).',
    inputSchema: {
      type: 'object',
      properties: {
        root: { type: 'string', description: 'Root path to search (default: "game").' },
        name: { type: 'string', description: 'Optional script name substring filter.' },
        limit: { type: 'integer', minimum: 1, maximum: 500, description: 'Max scripts to return (default: 100).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'get_script_content',
    description: 'Decompile and read the Luau source of a LocalScript or ModuleScript with optional line slicing (requires Decompile permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path of the script.' },
        startLine: { type: 'integer', minimum: 1, description: '1-based start line (default: 1).' },
        endLine: { type: 'integer', minimum: 1, description: '1-based end line (default: startLine + 399).' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'script_grep',
    description: 'Search decompiled LocalScripts and ModuleScripts under a root for a string pattern (requires Decompile permission).',
    inputSchema: {
      type: 'object',
      properties: {
        query: { type: 'string', description: 'Case-insensitive text to search for.' },
        root: { type: 'string', description: 'Root path to scan (default: "game.ReplicatedStorage").' },
        maxScripts: { type: 'integer', minimum: 1, maximum: 100, description: 'Max scripts to decompile (default: 25).' },
        maxMatches: { type: 'integer', minimum: 1, maximum: 200, description: 'Max matching lines (default: 50).' },
      },
      required: ['query'],
      additionalProperties: false,
    },
  },
  {
    name: 'get_script_strings',
    description: 'Extract unique string literals from a script (requires Decompile permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path of the script.' },
        limit: { type: 'integer', minimum: 1, maximum: 1000, description: 'Max unique strings (default: 200).' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'open_in_notepad',
    description: 'Open a game script or arbitrary Luau code snippet directly inside DarkDex\'s Notepad window.',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Optional script instance path to decompile and open.' },
        code: { type: 'string', description: 'Optional raw Luau source code to display in Notepad.' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'check_script',
    description: 'Validate Luau syntax via loadstring without executing the code (requires Execute permission).',
    inputSchema: {
      type: 'object',
      properties: {
        code: { type: 'string', description: 'Luau source code to syntax-check.' },
      },
      required: ['code'],
      additionalProperties: false,
    },
  },
  {
    name: 'eval',
    description: 'Evaluate a Luau expression inside the live Roblox client and return its serialized value and captured print/warn output (requires Execute permission).',
    inputSchema: {
      type: 'object',
      properties: {
        expression: { type: 'string', description: 'Luau expression or block to evaluate.' },
      },
      required: ['expression'],
      additionalProperties: false,
    },
  },
  {
    name: 'execute',
    description: 'Execute arbitrary Luau code in the live Roblox client, returning result and captured print/warn output (requires Execute permission).',
    inputSchema: {
      type: 'object',
      properties: {
        code: { type: 'string', description: 'Luau script code to run.' },
      },
      required: ['code'],
      additionalProperties: false,
    },
  },
  {
    name: 'set_property',
    description: 'Set a property or attribute on a Roblox instance. Supports primitives, Enums ("Enum.Material.Neon"), hex colors ("#3484F6"), and structured objects ({_type:"Vector3",x,y,z}, Color3, UDim2, CFrame, BrickColor) (requires Modify permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path.' },
        property: { type: 'string', description: 'Property or attribute name.' },
        value: { description: 'New value (primitive, Enum string, or typed object).' },
        valueType: { type: 'string', description: 'Optional explicit Roblox type hint (e.g. "Vector3", "Color3", "UDim2", "CFrame", "Instance").' },
        isAttribute: { type: 'boolean', description: 'Set true to set an Instance Attribute.' },
      },
      required: ['path', 'property', 'value'],
      additionalProperties: false,
    },
  },
  {
    name: 'create_instance',
    description: 'Create a new Roblox Instance under a parent path with optional initial properties (requires Modify permission).',
    inputSchema: {
      type: 'object',
      properties: {
        className: { type: 'string', description: 'Roblox ClassName (e.g. "Part", "Folder", "Highlight").' },
        parent: { type: 'string', description: 'Parent instance path (default: "game.Workspace").' },
        name: { type: 'string', description: 'Optional Name for the created instance.' },
        properties: { type: 'object', description: 'Optional map of initial properties to set.' },
      },
      required: ['className'],
      additionalProperties: false,
    },
  },
  {
    name: 'clone_instance',
    description: 'Clone an existing instance into a parent container (requires Modify permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Source instance path to clone.' },
        parent: { type: 'string', description: 'Optional destination parent path (defaults to source\'s parent).' },
        name: { type: 'string', description: 'Optional name for the clone.' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'destroy_instance',
    description: 'Destroy an instance by path (requires Modify permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path to destroy.' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'teleport_player',
    description: 'Teleport LocalPlayer\'s character to coordinates (x, y, z), a target Part/Model path, or another player\'s name (requires Modify permission).',
    inputSchema: {
      type: 'object',
      properties: {
        x: { type: 'number' },
        y: { type: 'number' },
        z: { type: 'number' },
        targetPath: { type: 'string', description: 'Optional BasePart or Model path.' },
        playerName: { type: 'string', description: 'Optional target Player.Name.' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'list_remotes',
    description: 'Find all RemoteEvents, RemoteFunctions, UnreliableRemoteEvents, and Bindables under a root (requires Remotes permission).',
    inputSchema: {
      type: 'object',
      properties: {
        root: { type: 'string', description: 'Root path (default: "game").' },
        name: { type: 'string', description: 'Optional name substring filter.' },
        limit: { type: 'integer', minimum: 1, maximum: 500, description: 'Max results (default: 120).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'fire_remote',
    description: 'Invoke FireServer / InvokeServer / Fire / Invoke on a Remote or Bindable instance with arguments (requires Remotes permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full path of the RemoteEvent / RemoteFunction / Bindable.' },
        args: { type: 'array', items: {}, description: 'Positional arguments array.' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'remote_spy',
    description: 'Temporarily hook outgoing FireServer / InvokeServer remote traffic for a bounded duration and return captured calls (requires Remotes permission).',
    inputSchema: {
      type: 'object',
      properties: {
        duration: { type: 'number', minimum: 0.5, maximum: 15, description: 'Capture duration in seconds (default: 4).' },
        filter: { type: 'string', description: 'Optional remote name substring filter.' },
        limit: { type: 'integer', minimum: 1, maximum: 200, description: 'Max captured calls (default: 60).' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'list_connections',
    description: 'List active Lua signal connections on an instance\'s event (e.g. Activated, OnClientEvent) via getconnections (requires Remotes permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path.' },
        signal: { type: 'string', description: 'Signal property name (e.g. "Activated", "OnClientEvent").' },
      },
      required: ['path', 'signal'],
      additionalProperties: false,
    },
  },
  {
    name: 'click_button',
    description: 'Trigger a Roblox GuiButton (TextButton/ImageButton) via firesignal/getconnections (requires UIAuto permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path of the GuiButton.' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'type_text_box',
    description: 'Focus a Roblox TextBox, set its text, and optionally submit (requires UIAuto permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Full instance path of the TextBox.' },
        text: { type: 'string', description: 'Text to type.' },
        submit: { type: 'boolean', description: 'ReleaseFocus(true) after typing (default: true).' },
      },
      required: ['path', 'text'],
      additionalProperties: false,
    },
  },
  {
    name: 'list_files',
    description: 'List files inside the executor\'s sandboxed workspace directory (requires Files permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Relative directory inside executor workspace (default: "").' },
      },
      additionalProperties: false,
    },
  },
  {
    name: 'read_file',
    description: 'Read a file from the executor\'s sandboxed workspace directory (requires Files permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Relative file path inside executor workspace.' },
      },
      required: ['path'],
      additionalProperties: false,
    },
  },
  {
    name: 'write_file',
    description: 'Write a file inside the executor\'s sandboxed workspace directory (requires Files permission).',
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'Relative file path inside executor workspace.' },
        content: { type: 'string', description: 'File contents to write.' },
      },
      required: ['path', 'content'],
      additionalProperties: false,
    },
  },
  {
    name: 'save_instance',
    description: 'Trigger DarkDex\'s Wave-safe SaveInstance to export the current place to executor workspace (requires Files permission).',
    inputSchema: {
      type: 'object',
      properties: {
        Decompile: { type: 'boolean' },
        NilInstances: { type: 'boolean' },
        RemovePlayerCharacters: { type: 'boolean' },
        FileName: { type: 'string' },
      },
      additionalProperties: true,
    },
  },
];

module.exports = { TOOLS };
