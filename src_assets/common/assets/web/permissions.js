/**
 * Client permissions, mirroring `enum class PERM` in src/crypto.h.
 * Shared by the client management page (pin.html) and the default permissions setting (General tab).
 */
export const permissionMapping = {
  // Input permission group
  input_controller: 0x00000100,
  input_touch: 0x00000200,
  input_pen: 0x00000400,
  input_mouse: 0x00000800,
  input_kbd: 0x00001000,
  _all_inputs: 0x00001F00,

  // Operation permission group
  clipboard_set: 0x00010000,
  clipboard_read: 0x00020000,
  file_upload: 0x00040000,
  file_dwnload: 0x00080000,
  server_cmd: 0x00100000,
  _all_operations: 0x001F0000,

  // Action permission group
  list: 0x01000000,
  view: 0x02000000,
  launch: 0x04000000,
  _allow_view: 0x06000000,
  _all_actions: 0x07000000,

  // Special permissions
  _default: 0x03000000,
  _no: 0x00000000,
  _all: 0x071F1F00
};

export const permissionGroups = [
  { name: 'Action', permissions: [
    {
      name: 'list',
      suppressed_by: ['view', 'launch']
    }, {
      name: 'view',
      suppressed_by: ['launch']
    }, {
      name: 'launch',
      suppressed_by: []
    }
  ] },
  { name: 'Operation', permissions: [
    {
      name: 'clipboard_set',
      suppressed_by: []
    },
    {
      name: 'clipboard_read',
      suppressed_by: []
    },
    {
      name: 'server_cmd',
      suppressed_by: []
    }
  ] },
  { name: 'Input', permissions: [
    {
      name: 'input_controller',
      suppressed_by: []
    }, {
      name: 'input_touch',
      suppressed_by: []
    }, {
      name: 'input_pen',
      suppressed_by: []
    }, {
      name: 'input_mouse',
      suppressed_by: []
    }, {
      name: 'input_kbd',
      suppressed_by: []
    }
  ] },
];

export function permToStr(perm) {
  const permSegments = [];
  permSegments.push((perm >> 24) & 0xFF);
  permSegments.push((perm >> 16) & 0xFF);
  permSegments.push((perm >> 8) & 0xFF);
  return permSegments.map(seg => seg.toString(16).toUpperCase().padStart(2, '0')).join(' ');
}

export function checkPermission(perm, permission) {
  return (perm & permissionMapping[permission]) !== 0;
}

export function isSuppressed(perm, permission, suppressed_by) {
  for (const suppressed of suppressed_by) {
    if (checkPermission(perm, suppressed)) {
      return true;
    }
  }
  return false;
}
