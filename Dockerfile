
FROM nginx:1.14.0

# 删除默认配置
RUN rm /etc/nginx/conf.d/default.conf

# 复制统一网关配置
COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
