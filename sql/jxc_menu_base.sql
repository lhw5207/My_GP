-- =============================================
-- 进销存管理：基础资料三模块菜单（商品分类/供应商/会员）
-- 说明：在 ry_jxc 库执行；"进销存管理"目录ID=2000（由 jxc_menu_product.sql 创建）
-- =============================================

SET @dirId = (SELECT menu_id FROM sys_menu WHERE menu_name='进销存管理' AND parent_id=0 LIMIT 1);

-- 1. 商品分类
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('商品分类', @dirId, 2, 'category', 'jxc/category/index', 1, 0, 'C', '0', '0', 'jxc:category:list', 'tree', 'admin', sysdate(), '', NULL, '商品分类菜单');
SET @m1 := LAST_INSERT_ID();
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('商品分类查询', @m1, 1, '#', '', 1, 0, 'F', '0', '0', 'jxc:category:query', '#', 'admin', sysdate(), '', NULL, ''),
('新增', @m1, 2, '#', '', 1, 0, 'F', '0', '0', 'jxc:category:add', '#', 'admin', sysdate(), '', NULL, ''),
('修改', @m1, 3, '#', '', 1, 0, 'F', '0', '0', 'jxc:category:edit', '#', 'admin', sysdate(), '', NULL, ''),
('删除', @m1, 4, '#', '', 1, 0, 'F', '0', '0', 'jxc:category:remove', '#', 'admin', sysdate(), '', NULL, ''),
('导出', @m1, 5, '#', '', 1, 0, 'F', '0', '0', 'jxc:category:export', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_role_menu (role_id, menu_id) VALUES (1, @m1);
INSERT INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE parent_id = @m1;

-- 2. 供应商管理
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('供应商管理', @dirId, 3, 'supplier', 'jxc/supplier/index', 1, 0, 'C', '0', '0', 'jxc:supplier:list', 'peoples', 'admin', sysdate(), '', NULL, '供应商管理菜单');
SET @m2 := LAST_INSERT_ID();
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('供应商查询', @m2, 1, '#', '', 1, 0, 'F', '0', '0', 'jxc:supplier:query', '#', 'admin', sysdate(), '', NULL, ''),
('新增', @m2, 2, '#', '', 1, 0, 'F', '0', '0', 'jxc:supplier:add', '#', 'admin', sysdate(), '', NULL, ''),
('修改', @m2, 3, '#', '', 1, 0, 'F', '0', '0', 'jxc:supplier:edit', '#', 'admin', sysdate(), '', NULL, ''),
('删除', @m2, 4, '#', '', 1, 0, 'F', '0', '0', 'jxc:supplier:remove', '#', 'admin', sysdate(), '', NULL, ''),
('导出', @m2, 5, '#', '', 1, 0, 'F', '0', '0', 'jxc:supplier:export', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_role_menu (role_id, menu_id) VALUES (1, @m2);
INSERT INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE parent_id = @m2;

-- 3. 会员管理
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('会员管理', @dirId, 4, 'member', 'jxc/member/index', 1, 0, 'C', '0', '0', 'jxc:member:list', 'user', 'admin', sysdate(), '', NULL, '会员管理菜单');
SET @m3 := LAST_INSERT_ID();
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
VALUES ('会员查询', @m3, 1, '#', '', 1, 0, 'F', '0', '0', 'jxc:member:query', '#', 'admin', sysdate(), '', NULL, ''),
('新增', @m3, 2, '#', '', 1, 0, 'F', '0', '0', 'jxc:member:add', '#', 'admin', sysdate(), '', NULL, ''),
('修改', @m3, 3, '#', '', 1, 0, 'F', '0', '0', 'jxc:member:edit', '#', 'admin', sysdate(), '', NULL, ''),
('删除', @m3, 4, '#', '', 1, 0, 'F', '0', '0', 'jxc:member:remove', '#', 'admin', sysdate(), '', NULL, ''),
('导出', @m3, 5, '#', '', 1, 0, 'F', '0', '0', 'jxc:member:export', '#', 'admin', sysdate(), '', NULL, '');
INSERT INTO sys_role_menu (role_id, menu_id) VALUES (1, @m3);
INSERT INTO sys_role_menu (role_id, menu_id) SELECT 1, menu_id FROM sys_menu WHERE parent_id = @m3;

-- 核验
SELECT menu_id, menu_name, parent_id, menu_type, path, component, perms FROM sys_menu WHERE menu_id >= @m1 ORDER BY menu_id;
