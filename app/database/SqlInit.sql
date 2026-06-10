-- ============================================
-- 项目数据库初始化脚本
-- ============================================
-- 使用方式：
--   mysql -u root -p < SqlInit.sql
-- ============================================

-- 创建数据库（如尚未创建）
-- CREATE DATABASE IF NOT EXISTS project_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE project_db;

-- ============================================
-- 1. 基础表（无外键依赖）
-- ============================================

-- 示例：用户表
-- CREATE TABLE users (
--     id         BIGINT       AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
--     username   VARCHAR(50)  NOT NULL COMMENT '用户名',
--     password   VARCHAR(255) NOT NULL COMMENT '密码（加密存储）',
--     name       VARCHAR(50)  NOT NULL COMMENT '昵称',
--     created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
--     updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
--     UNIQUE KEY uk_username (username)
-- ) COMMENT '用户表';

-- 初始数据
-- INSERT INTO users (username, password, name) VALUES
-- ('admin',   '$2a$10$xxx', '管理员'),
-- ('jordan',  '$2a$10$xxx', 'Jordan');

-- ============================================
-- 2. 关联表（有外键依赖）
-- ============================================

-- 示例：依赖 users 的表
-- CREATE TABLE plans (
--     id         BIGINT       AUTO_INCREMENT PRIMARY KEY COMMENT '计划ID',
--     user_id    BIGINT       NOT NULL COMMENT '所属用户ID',
--     title      VARCHAR(200) NOT NULL COMMENT '计划标题',
--     created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
--     updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
--     CONSTRAINT fk_plans_user FOREIGN KEY (user_id) REFERENCES users(id)
-- ) COMMENT '计划表';

-- 初始数据
-- INSERT INTO plans (user_id, title) VALUES
-- (1, '示例计划'),
-- (2, '学习计划');
