package com.library.filters;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletRequestWrapper;
import java.io.IOException;

/**
 * XSSFilter - Global Cross-Site Scripting prevention.
 * Wraps user requests to sanitize any dangerous input from parameters or headers.
 */
@WebFilter("/*")
public class XSSFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        chain.doFilter(new XSSRequestWrapper((HttpServletRequest) request), response);
    }

    @Override
    public void destroy() {}

    /**
     * Request wrapper to sanitize incoming parameters
     */
    static class XSSRequestWrapper extends HttpServletRequestWrapper {
        public XSSRequestWrapper(HttpServletRequest servletRequest) {
            super(servletRequest);
        }

        @Override
        public String[] getParameterValues(String parameter) {
            String[] values = super.getParameterValues(parameter);
            if (values == null) {
                return null;
            }
            int count = values.length;
            String[] encodedValues = new String[count];
            for (int i = 0; i < count; i++) {
                encodedValues[i] = stripXSS(values[i]);
            }
            return encodedValues;
        }

        @Override
        public String getParameter(String parameter) {
            return stripXSS(super.getParameter(parameter));
        }

        @Override
        public String getHeader(String name) {
            return stripXSS(super.getHeader(name));
        }

        private String stripXSS(String value) {
            if (value != null) {
                // NOTE: It's highly recommended to use the ESAPI library for enterprise XSS prevention.
                // This is a basic custom implementation.
                
                // Avoid null characters
                value = value.replaceAll("\0", "");
                
                // Remove all sections that match a pattern
                value = value.replaceAll("<script>(.*?)</script>", "");
                value = value.replaceAll("src[\r\n]*=[\r\n]*\\\'(.*?)\\\'", "");
                value = value.replaceAll("src[\r\n]*=[\r\n]*\\\"(.*?)\\\"", "");
                value = value.replaceAll("</script>", "");
                value = value.replaceAll("<script(.*?)>", "");
                value = value.replaceAll("eval\\((.*?)\\)", "");
                value = value.replaceAll("expression\\((.*?)\\)", "");
                value = value.replaceAll("javascript:", "");
                value = value.replaceAll("vbscript:", "");
                value = value.replaceAll("onload(.*?)=", "");
                value = value.replaceAll("onerror(.*?)=", "");
            }
            return value;
        }
    }
}
